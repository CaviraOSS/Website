#!/usr/bin/env bash
set -euo pipefail

REPO="CaviraOSS/Files"
CHANNEL="latest"
VERSION=""
UNINSTALL=0

while [ $# -gt 0 ]; do
	case "$1" in
		--nightly)
			CHANNEL="nightly"
			shift
			;;
		--version)
			VERSION="${2:-}"
			if [ -z "$VERSION" ]; then
				echo "Error: --version requires a tag (e.g. v0.2.0)" >&2
				exit 1
			fi
			CHANNEL="tag"
			shift 2
			;;
		--uninstall)
			UNINSTALL=1
			shift
			;;
		-h|--help)
			cat <<'EOF'
Usage: installer.sh [options]

Install or uninstall Cavira Files from GitHub Releases (.zst).

Options:
  --nightly          Install the latest rolling nightly build
  --version <tag>    Install a specific release tag (e.g. v0.2.0)
  --uninstall        Remove installed Cavira Files files from /usr
  -h, --help         Show this help message
EOF
			exit 0
			;;
		*)
			echo "Error: unknown argument '$1'" >&2
			exit 1
			;;
	esac
done

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
	if command -v sudo >/dev/null 2>&1; then
		SUDO="sudo"
	else
		echo "Error: root privileges or sudo are required to modify /usr" >&2
		exit 1
	fi
fi

if [ "$UNINSTALL" -eq 1 ]; then
	echo "Removing Cavira Files from /usr..."
	$SUDO rm -f /usr/bin/files /usr/share/applications/app.cavira.files.desktop \
		/usr/share/icons/hicolor/32x32/apps/cavira-files.png \
		/usr/share/icons/hicolor/128x128/apps/cavira-files.png \
		/usr/share/icons/hicolor/256x256/apps/cavira-files.png
	$SUDO rm -rf /usr/lib/files
	command -v update-desktop-database >/dev/null 2>&1 && $SUDO update-desktop-database -q /usr/share/applications || true
	command -v gtk-update-icon-cache >/dev/null 2>&1 && $SUDO gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
	echo "Uninstalled Cavira Files."
	exit 0
fi

for tool in curl zstd; do
	if ! command -v "$tool" >/dev/null 2>&1; then
		echo "Error: required tool '$tool' is not installed" >&2
		exit 1
	fi
done

EXTRACT_TOOL=""
if command -v bsdtar >/dev/null 2>&1; then
	EXTRACT_TOOL="bsdtar"
elif command -v tar >/dev/null 2>&1; then
	EXTRACT_TOOL="tar"
else
	echo "Error: required tool 'tar' or 'bsdtar' is not installed" >&2
	exit 1
fi

ARCH="$(uname -m)"
if [ "$ARCH" != "x86_64" ]; then
	echo "Error: unsupported architecture '$ARCH' (only x86_64 builds are published)" >&2
	exit 1
fi

case "$CHANNEL" in
	latest) API_URL="https://api.github.com/repos/${REPO}/releases/latest" ;;
	nightly) API_URL="https://api.github.com/repos/${REPO}/releases/tags/nightly" ;;
	tag) API_URL="https://api.github.com/repos/${REPO}/releases/tags/${VERSION}" ;;
esac

TMPDIR="$(mktemp -d)"
cleanup() {
	rm -rf "$TMPDIR"
}
trap cleanup EXIT

echo "Fetching release metadata from ${REPO} (${CHANNEL}${VERSION:+: $VERSION})..."
META="$(curl -fsSL --retry 3 -H "Accept: application/vnd.github+json" "$API_URL")"

ASSET_URL="$(printf '%s' "$META" | grep -oE 'https://github\.com/[^"]+/files-x86_64\.zst' | head -n 1 || true)"
if [ -z "$ASSET_URL" ]; then
	ASSET_URL="$(printf '%s' "$META" | grep -oE 'https://github\.com/[^"]+/files-x86_64-[^"]+\.zst' | head -n 1 || true)"
fi
if [ -z "$ASSET_URL" ]; then
	echo "Error: could not find a .zst archive in the selected release" >&2
	exit 1
fi

ASSET_NAME="$(basename "$ASSET_URL")"
ARCHIVE_PATH="${TMPDIR}/${ASSET_NAME}"

echo "Downloading ${ASSET_NAME}..."
curl -fSL --retry 3 -o "$ARCHIVE_PATH" "$ASSET_URL"

EXPECTED_HASH="$(printf '%s' "$META" | grep -oE "[0-9a-f]{64}[[:space:]]+${ASSET_NAME}" | awk '{print $1}' | head -n 1 || true)"
if [ -z "$EXPECTED_HASH" ]; then
	EXPECTED_HASH="$(printf '%s' "$META" | tr '\n' ' ' | sed 's/}[[:space:]]*,[[:space:]]*{/}\n{/g' | grep -E "\"name\"[[:space:]]*:[[:space:]]*\"${ASSET_NAME}\"" | grep -oE '"digest"[[:space:]]*:[[:space:]]*"sha256:[0-9a-f]{64}"' | grep -oE '[0-9a-f]{64}' | head -n 1 || true)"
fi
if [ -n "$EXPECTED_HASH" ] && command -v sha256sum >/dev/null 2>&1; then
	ACTUAL_HASH="$(sha256sum "$ARCHIVE_PATH" | awk '{print $1}')"
	if [ "$ACTUAL_HASH" != "$EXPECTED_HASH" ]; then
		echo "Error: SHA-256 mismatch (expected ${EXPECTED_HASH}, got ${ACTUAL_HASH})" >&2
		exit 1
	fi
	echo "SHA-256 verified."
fi

STAGE_DIR="${TMPDIR}/extract"
mkdir -p "$STAGE_DIR"

echo "Extracting ${ASSET_NAME}..."
if [ "$EXTRACT_TOOL" = "bsdtar" ]; then
	bsdtar -xf "$ARCHIVE_PATH" -C "$STAGE_DIR"
else
	zstd -dc "$ARCHIVE_PATH" | tar -xf - -C "$STAGE_DIR"
fi

if [ ! -d "${STAGE_DIR}/usr" ]; then
	echo "Error: archive does not contain a usr/ tree" >&2
	exit 1
fi

echo "Installing to /usr..."
$SUDO cp -a "${STAGE_DIR}/usr/." /usr/
$SUDO chmod 755 /usr/bin/files

command -v update-desktop-database >/dev/null 2>&1 && $SUDO update-desktop-database -q /usr/share/applications || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && $SUDO gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true

echo "Installed Cavira Files successfully. Run 'files' to launch."
