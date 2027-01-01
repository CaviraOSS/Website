<script>
	import { onMount } from "svelte";
	import Lenis from "lenis";
	import "lenis/dist/lenis.css";
	import Cursor from "$lib/includes/Cursor.svelte";
	import Copy from "$lib/components/Copy.svelte";
	import icons from "$lib/icons";

	const REPO = "https://github.com/CaviraOSS/Files";
	const RELEASES = `${REPO}/releases`;
	const LATEST_RELEASE = `${REPO}/releases/latest`;
	const DISCORD = "https://cavira.app/discord";
	const RELEASE_CHANNEL = "Alpha";

	const previews = [
		{
			src: "/assets/images/files/image%2061.png",
			title: "Image viewer & adjustments",
			description: "Zoom, inspect metadata, and fine-tune light and color directly inside the app without opening an external editor.",
		},
		{
			src: "/assets/images/files/image%2056.png",
			title: "Git panel",
			description: "See branch state, working tree status, commit history, and remotes right from the footer. Fetch, pull, push, switch branches, or open a terminal in place.",
		},
		{
			src: "/assets/images/files/image%2064.png",
			title: "Storage overview",
			description: "Break down disk usage across media libraries, archives, caches, and developer directories at a glance.",
		},
		{
			src: "/assets/images/files/image%2065.png",
			title: "Storage cleanup",
			description: "Surface VM disks, VHDs, build artifacts, caches, and large files with instant filtering and permanent delete.",
		},
		{
			src: "/assets/images/files/image%2059.png",
			title: "LAN Quick Share",
			description: "Discover nearby devices over mDNS, approve incoming transfers, and send files over an encrypted local handshake.",
		},
		{
			src: "/assets/images/files/image%2066.png",
			title: "Plugins manager",
			description: "Automatically detects your package manager and lists optional tools like ntfs-3g and ffmpeg with copyable install commands.",
		},
		{
			src: "/assets/images/files/image%2062.png",
			title: "Archive browsing",
			description: "Step directly inside archives with normal breadcrumb navigation, preview entries, or export everything to any folder.",
		},
		{
			src: "/assets/images/files/image%2055.png",
			title: "File operations",
			description: "Monitor copies, renames, and moves in a compact queue with lockable controls and quick cleanup for finished tasks.",
		},
		{
			src: "/assets/images/files/image%2063.png",
			title: "Path bar & completion",
			description: "Edit paths directly with live directory autocomplete and keep multiple folders open across draggable tabs.",
		},
		{
			src: "/assets/images/files/image%2057.png",
			title: "ADB & MTP access",
			description: "Switch between ADB and MTP on connected Android devices straight from a unified right-click menu.",
		},
	];

	const featureGroups = [
		{
			id: "workspace",
			label: "Workspace",
			items: [
				{ name: "BSP tiling", detail: "Split panels with drag-move preview, resize HUD, and hover-to-focus." },
				{ name: "Flexible views", detail: "Switch between list, grid, and column layouts with natural sorting." },
				{ name: "Instant find", detail: "Type-to-jump inside the active panel or search recursively by content." },
				{ name: "Custom sidebars", detail: "Resize Places and Details panes and reorder pinned folders." },
			],
		},
		{
			id: "safety",
			label: "Safety",
			items: [
				{ name: "Full queue control", detail: "Pause, resume, cancel, and resolve conflicts with merge or rename." },
				{ name: "Checksums", detail: "Verify integrity with MD5, SHA-1, SHA-256, SHA-384, and SHA-512." },
				{ name: "Global drag & drop", detail: "Move files across tabs and apps, or drop URLs straight to download." },
				{ name: "Unified Trash", detail: "Filter and restore across local drives, ADB, and Android .trashed-* files." },
			],
		},
		{
			id: "devices",
			label: "Devices",
			items: [
				{ name: "Drive recovery", detail: "Mount and unmount drives with NTFS hibernation recovery and blocker lists." },
				{ name: "Health & containers", detail: "Inspect cached SMART health on Linux and browse Docker containers." },
				{ name: "Wide format support", detail: "Open TAR, 7Z, RAR, ISO, APK, VHD, QCOW2, and content-sniffed IMG files." },
				{ name: "Smart media", detail: "Video hover previews, APK icon extraction, and MPEG-TS detection." },
			],
		},
		{
			id: "desktop",
			label: "Desktop",
			items: [
				{ name: "App & editor control", detail: "Set per-extension defaults and launch Neovim, Helix, Vim, or Nano." },
				{ name: "Built-in updater", detail: "Track Releases or Commits with live logs and verified downloads." },
				{ name: "Deep theming", detail: "Tune colors, opacity, Hyprland blur, and IEC or SI size units." },
				{ name: "Keybinds & sync", detail: "Remap shortcuts with conflict checks and live cross-window sync." },
			],
		},
	];

	const downloadOptions = [
		{
			id: "script",
			label: "Installer",
			command: "curl -fsSL https://cavira.app/files.sh | bash",
			note: "Recommended for Linux.",
			actionLabel: "View releases",
			href: LATEST_RELEASE,
		},
		{
			id: "pacman",
			label: "Pacman",
			command: "curl -fSL -o /tmp/files-x86_64.zst https://github.com/CaviraOSS/Files/releases/latest/download/files-x86_64.zst && sudo pacman -U /tmp/files-x86_64.zst",
			note: "Recommended for Arch Linux and derivatives.",
			actionLabel: "Download .zst",
			href: `${LATEST_RELEASE}/download/files-x86_64.zst`,
		},
		{
			id: "appimage",
			label: "AppImage",
			command: "chmod +x files-x86_64.appimage && ./files-x86_64.appimage",
			note: "Portable Linux build with no installation required.",
			actionLabel: "Download AppImage",
			href: `${LATEST_RELEASE}/download/files-x86_64.appimage`,
		},
		{
			id: "windows",
			label: "Windows",
			command: null,
			note: "Download the Windows NSIS (.exe) installer directly from the latest GitHub release.",
			actionLabel: "Download for Windows",
			href: `${LATEST_RELEASE}/download/files-x86_64.exe`,
		},
	];

	let activePreviewIndex = $state(-1);
	let activeGroupId = $state("workspace");
	let activeDownloadId = $state("script");
	const activePreview = $derived(activePreviewIndex >= 0 ? previews[activePreviewIndex] : null);
	const activeGroup = $derived(featureGroups.find((g) => g.id === activeGroupId) || featureGroups[0]);
	const activeDownload = $derived(downloadOptions.find((o) => o.id === activeDownloadId) || downloadOptions[0]);

	function reveal(node, delay = 0) {
		const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
		if (reduced) {
			node.dataset.revealed = "true";
			return {};
		}

		node.dataset.reveal = "true";
		node.dataset.revealed = "false";
		if (delay) node.style.transitionDelay = `${delay}ms`;

		const observer = new IntersectionObserver(
			(entries) => {
				for (const entry of entries) {
					if (!entry.isIntersecting) continue;
					node.dataset.revealed = "true";
					observer.unobserve(node);
				}
			},
			{ threshold: 0.06, rootMargin: "0px 0px -2% 0px" },
		);

		observer.observe(node);

		return {
			destroy() {
				observer.disconnect();
			},
		};
	}

	function openPreview(index) {
		activePreviewIndex = index;
	}

	function closePreview() {
		activePreviewIndex = -1;
	}

	function stepPreview(delta) {
		if (activePreviewIndex < 0) return;
		activePreviewIndex = (activePreviewIndex + delta + previews.length) % previews.length;
	}

	function handleKeydown(event) {
		if (activePreviewIndex < 0) return;
		if (event.key === "Escape") closePreview();
		if (event.key === "ArrowRight") stepPreview(1);
		if (event.key === "ArrowLeft") stepPreview(-1);
	}

	let scrolled = $state(false);
	let zoomProgress = $state(0);
	let bgLoaded = $state(false);
	let mounted = $state(false);
	let bgImgEl = $state(null);
	let heroTrackEl = $state(null);

	const showHeader = $derived(zoomProgress > 0.72 || scrolled);
	const zoomCurve = $derived(Math.pow(zoomProgress, 1.05));
	const frameScale = $derived(1 + zoomCurve * 0.92);
	const frameBlur = $derived(Math.pow(zoomProgress, 1.35) * 18);
	const frameOpacity = $derived(zoomProgress < 0.52 ? 1 : Math.max(0, 1 - (zoomProgress - 0.52) / 0.4));
	const chromeBorderOpacity = $derived(Math.max(0, 1 - zoomProgress / 0.42));
	const frameRadius = $derived(Math.max(0, 15 * (1 - Math.min(1, zoomProgress / 0.45))));
	const contentScale = $derived(1 + zoomProgress * 0.15);
	const contentGlide = $derived(1 - Math.pow(1 - zoomProgress, 2.2));
	const heroBackdropAlpha = $derived(0.08 + Math.pow(zoomProgress, 0.78) * 0.78);
	const heroBackdropBlur = $derived(zoomProgress * 32);
	const ambientOpacity = $derived(bgLoaded ? Math.max(0, (0.55 + Math.sin(zoomProgress * Math.PI) * 0.35) * (1 - Math.pow(zoomProgress, 1.8))) : 0.2);
	const ambientScale = $derived(1 + zoomProgress * 0.45);
	const edgeVignetteOpacity = $derived(Math.max(0, 1 - zoomProgress * 1.25));
	const stageBottomFadeOpacity = $derived(Math.min(1, Math.max(0, (zoomProgress - 0.5) / 0.45)));

	function updateScroll() {
		const y = window.scrollY;
		if (heroTrackEl) {
			const maxDistance = Math.max(1, heroTrackEl.offsetHeight - window.innerHeight);
			const raw = (y - heroTrackEl.offsetTop) / maxDistance;
			zoomProgress = Math.min(1, Math.max(0, raw));
			scrolled = y > maxDistance * 0.72;
		} else {
			scrolled = y > 24;
		}
	}

	$effect(() => {
		const lenis = new Lenis({
			autoRaf: true,
			duration: 1.25,
			easing: (t) => Math.min(1, 1.001 - Math.pow(1.8, -10 * t)),
			orientation: "vertical",
			gestureOrientation: "vertical",
			smoothWheel: true,
			wheelMultiplier: 1,
			touchMultiplier: 1.5,
		});

		lenis.on("scroll", updateScroll);

		return () => {
			lenis.off("scroll", updateScroll);
			lenis.destroy();
		};
	});

	onMount(() => {
		requestAnimationFrame(() => {
			mounted = true;
		});

		if (bgImgEl?.complete && bgImgEl.naturalWidth > 0) {
			bgLoaded = true;
		}

		updateScroll();
		window.addEventListener("scroll", updateScroll, { passive: true });
		window.addEventListener("resize", updateScroll, { passive: true });
		return () => {
			window.removeEventListener("scroll", updateScroll);
			window.removeEventListener("resize", updateScroll);
		};
	});
</script>

<svelte:window onkeydown={handleKeydown} />

<Cursor />

<svelte:head>
	<meta name="description" content="Desktop file explorer with BSP tiling panels, archive and disk image browsing, ADB/MTP support, drive management, and LAN Quick Share." />
</svelte:head>

<div
	class="files-page min-h-svh w-full overflow-x-clip bg-black text-zinc-200 relative selection:bg-white/20"
	style="--p: {zoomProgress}; --glide: {contentGlide}; --frame-scale: {frameScale}; --frame-blur: {frameBlur}px; --frame-opacity: {frameOpacity}; --frame-radius: {frameRadius}px; --chrome-border: {chromeBorderOpacity}; --content-scale: {contentScale};">
	<header
		class="fixed top-4 inset-x-0 z-50 px-4 flex justify-center pointer-events-none transition-[opacity,transform,filter] duration-[550ms] ease-[cubic-bezier(0.16,1,0.3,1)] motion-reduce:transition-opacity motion-reduce:duration-200 motion-reduce:blur-none motion-reduce:transform-none {showHeader
			? 'opacity-100 translate-y-0 blur-0'
			: 'opacity-0 -translate-y-2.5 blur-[8px]'}">
		<nav class="flex items-center h-12 px-2 rounded-full border border-white/[0.1] bg-[#0a0a0c]/85 backdrop-blur-xl shadow-[0_14px_40px_rgba(0,0,0,0.7)] {showHeader ? 'pointer-events-auto' : 'pointer-events-none'}">
			<a href="#top" class="flex items-center gap-2 pl-2.5 pr-3 h-8 rounded-full text-sm font-medium text-white hover:bg-white/[0.06] transition-colors shrink-0">
				<img src="/assets/files.svg" alt="Files" class="size-4 object-contain" />
				<span>Files</span>
			</a>

			<span class="hidden sm:block w-px h-4 bg-white/[0.1] mx-1"></span>

			<div class="hidden sm:flex items-center gap-0.5 text-[13px] text-zinc-400">
				<a href="#features" class="h-8 px-3 inline-flex items-center rounded-full hover:text-white hover:bg-white/[0.06] transition-colors">Features</a>
				<a href="#download" class="h-8 px-3 inline-flex items-center rounded-full hover:text-white hover:bg-white/[0.06] transition-colors">Download</a>
			</div>

			<span class="w-px h-4 bg-white/[0.1] mx-1.5"></span>

			<div class="flex items-center gap-1.5">
				<a href={DISCORD} target="_blank" rel="noreferrer" aria-label="Discord" class="h-8 px-2.5 sm:px-3 rounded-full text-zinc-300 hover:text-white hover:bg-white/[0.08] text-[13px] inline-flex items-center gap-1.5 transition-colors shrink-0">
					{@html icons.get("discord", "size-4")}
					<span class="hidden sm:inline">Discord</span>
				</a>

				<a href={REPO} target="_blank" rel="noreferrer" class="h-8 px-3.5 rounded-full bg-white text-black hover:bg-zinc-200 text-[13px] font-medium inline-flex items-center gap-1.5 transition-colors shrink-0">
					<span>GitHub</span>
					{@html icons.get("arrowTop", "size-3 rotate-45")}
				</a>
			</div>
		</nav>
	</header>

	<main id="top" class="relative z-10">
		<section bind:this={heroTrackEl} class="relative w-full h-[230svh] bg-[#050506]">
			<div class="sticky top-0 h-svh w-full overflow-hidden bg-[#050506]">
				<video src="/assets/images/wallpaper.mp4" autoplay muted loop class="absolute inset-0 object-cover w-screen h-svh brightness-60"></video>

				<div class="pointer-events-none absolute inset-0 overflow-hidden transition-opacity duration-1000 ease-out will-change-[transform,opacity]" style="opacity: {ambientOpacity}; transform: scale({ambientScale});">
					<div class="ambient-orb-primary absolute left-1/2 top-1/2 w-[calc(var(--frame-w)*0.92)] h-[calc(var(--frame-h)*0.86)] -translate-x-1/2 -translate-y-1/2 rounded-full blur-[110px] will-change-transform motion-reduce:animate-none"></div>
					<div class="ambient-orb-secondary absolute left-[12%] top-[24%] w-[42vw] h-[42vw] max-w-[680px] max-h-[680px] rounded-full blur-[110px] will-change-transform motion-reduce:animate-none"></div>
					<div class="ambient-orb-accent absolute right-[10%] bottom-[14%] w-[38vw] h-[38vw] max-w-[620px] max-h-[620px] rounded-full blur-[110px] will-change-transform motion-reduce:animate-none"></div>
				</div>

				<div
					class="pointer-events-none absolute inset-0 will-change-[background-color,backdrop-filter] motion-reduce:backdrop-blur-none"
					style="
						background-color: rgba(5, 5, 6, {heroBackdropAlpha});
						backdrop-filter: blur({heroBackdropBlur}px) saturate({1 + zoomProgress * 0.14});
						-webkit-backdrop-filter: blur({heroBackdropBlur}px) saturate({1 + zoomProgress * 0.14});
					">
				</div>

				<div
					class="bg-frame-scroll absolute left-1/2 top-1/2 w-[var(--frame-w)] h-[var(--frame-h)] rounded-[var(--frame-radius)] overflow-hidden bg-[#050506]/[0.56] backdrop-blur-[24px] backdrop-saturate-[1.16] opacity-[var(--frame-opacity)] origin-[59.75%_56.7%] will-change-[transform,opacity,filter] max-md:top-auto max-md:bottom-5 max-md:origin-[50%_85%] motion-reduce:blur-none motion-reduce:backdrop-blur-none"
					style="
						filter: {frameBlur > 0.1 ? `blur(${frameBlur}px)` : 'none'};
						box-shadow: 0 36px 120px -20px rgba(0, 0, 0, calc(0.85 * var(--chrome-border))), 0 18px 50px -12px rgba(0, 0, 0, calc(0.75 * var(--chrome-border)));
					">
					<div
						class="w-full h-full will-change-[transform,opacity,filter] transition-[opacity,transform,filter] duration-[1050ms] ease-[cubic-bezier(0.16,1,0.3,1)] motion-reduce:transition-opacity motion-reduce:duration-200 motion-reduce:blur-none motion-reduce:transform-none {bgLoaded
							? 'opacity-[0.78] scale-100 blur-0'
							: 'opacity-0 scale-[0.96] blur-[18px]'}">
						<img bind:this={bgImgEl} src="/assets/images/filesbg.png" alt="" aria-hidden="true" draggable="false" onload={() => (bgLoaded = true)} class="bg-frame-img block w-full h-full scale-[1.015] scale-y-[1.018] origin-center select-none brightness-150" />
					</div>
					<div class="pointer-events-none absolute inset-0 rounded-[var(--frame-radius)] shadow-[inset_0_0_0_1px_rgba(255,255,255,0.1),inset_0_1px_0_0_rgba(255,255,255,0.18)]" style="opacity: var(--chrome-border);"></div>
				</div>

				<div
					class="pointer-events-none absolute inset-0"
					style="
						opacity: {edgeVignetteOpacity * 0.5};
						background: radial-gradient(ellipse 88% 88% at 50% 50%, transparent 60%, rgba(5, 5, 6, 0.42) 88%, rgba(5, 5, 6, 0.72) 100%);
					">
				</div>

				<div
					class="pointer-events-none absolute inset-x-0 bottom-0 h-[42vh]"
					style="
						opacity: {stageBottomFadeOpacity};
						background: linear-gradient(to bottom, rgba(5, 5, 6, 0) 0%, rgba(5, 5, 6, 0.72) 55%, #050506 100%);
					">
				</div>

				<div class="pointer-events-none absolute inset-0 transition-opacity duration-1000 ease-out {bgLoaded ? 'opacity-0' : 'opacity-100'}" style="background: radial-gradient(ellipse 62% 58% at 59.75% 56.7%, rgba(5, 5, 6, 0.68) 0%, #050506 76%);"></div>

				<div
					class="hero-content-layer absolute left-1/2 top-1/2 w-[calc(var(--frame-w)*0.7932)] h-[calc(var(--frame-h)*0.7346)] p-[clamp(0.75rem,calc(var(--frame-w)*0.024),2.5rem)] origin-center will-change-transform flex flex-col items-center justify-center text-center max-md:w-full max-md:h-auto max-md:max-w-full max-md:px-5 max-md:py-0">
					<div class="max-w-full flex flex-col items-center text-center">
						<a
							href={RELEASES}
							target="_blank"
							rel="noreferrer"
							class="inline-flex items-center gap-2 rounded-full bg-white/[0.04] hover:bg-white/[0.08] border border-white/10 text-zinc-300 px-[0.85em] py-[0.35em] text-[clamp(0.6875rem,calc(var(--frame-w)*0.0088),0.8125rem)] mb-[clamp(0.9rem,calc(var(--frame-h)*0.036),1.9rem)] max-md:text-xs max-md:mb-5 transition-[opacity,transform,filter,background-color] duration-[900ms] ease-[cubic-bezier(0.16,1,0.3,1)] delay-[100ms] motion-reduce:transition-opacity motion-reduce:duration-200 motion-reduce:blur-none motion-reduce:transform-none {mounted
								? 'opacity-100 translate-y-0 blur-0'
								: 'opacity-0 translate-y-3.5 blur-[10px]'}">
							<span class="size-1.5 rounded-full bg-emerald-400 shadow-[0_0_8px_rgba(52,211,153,0.75)]"></span>
							<span>{RELEASE_CHANNEL}</span>
							<span class="text-zinc-600">·</span>
							<span class="text-zinc-400">Linux &amp; Windows</span>
						</a>

						<h1
							class="font-medium tracking-[-0.03em] leading-[1.06] text-white text-[clamp(1.85rem,calc(var(--frame-w)*0.0475),4.75rem)] max-w-[12em] max-md:text-[clamp(2rem,9vw,2.75rem)] max-md:max-w-[14em] max-md:text-balance transition-[opacity,transform,filter] duration-[900ms] ease-[cubic-bezier(0.16,1,0.3,1)] delay-[220ms] motion-reduce:transition-opacity motion-reduce:duration-200 motion-reduce:blur-none motion-reduce:transform-none {mounted
								? 'opacity-100 translate-y-0 blur-0'
								: 'opacity-0 translate-y-3.5 blur-[10px]'}">
							Files, engineered for people who live in them.
						</h1>

						<p
							class="text-zinc-300/85 leading-relaxed mt-[clamp(0.75rem,calc(var(--frame-h)*0.03),1.65rem)] text-[clamp(0.8125rem,calc(var(--frame-w)*0.0124),1.125rem)] max-w-[60ch] text-balance max-md:mt-4 max-md:text-[0.9375rem] max-md:max-w-[36ch] transition-[opacity,transform,filter] duration-[900ms] ease-[cubic-bezier(0.16,1,0.3,1)] delay-[360ms] motion-reduce:transition-opacity motion-reduce:duration-200 motion-reduce:blur-none motion-reduce:transform-none {mounted
								? 'opacity-100 translate-y-0 blur-0'
								: 'opacity-0 translate-y-3.5 blur-[10px]'}">
							A dark glass desktop file explorer powered by Rust and Tauri v2 — with BSP tiling panels, archive and disk image browsing, ADB/MTP Android access, Docker inspection, and encrypted LAN Quick Share.
						</p>

						<div
							class="flex flex-wrap items-center justify-center gap-3 mt-[clamp(1rem,calc(var(--frame-h)*0.042),2.25rem)] max-md:mt-6 transition-[opacity,transform,filter] duration-[900ms] ease-[cubic-bezier(0.16,1,0.3,1)] delay-[500ms] motion-reduce:transition-opacity motion-reduce:duration-200 motion-reduce:blur-none motion-reduce:transform-none {mounted
								? 'opacity-100 translate-y-0 blur-0'
								: 'opacity-0 translate-y-3.5 blur-[10px]'}">
							<a
								href="#download"
								class="h-[clamp(2.15rem,calc(var(--frame-h)*0.056),2.75rem)] px-[clamp(1rem,calc(var(--frame-w)*0.015),1.35rem)] text-[clamp(0.75rem,calc(var(--frame-w)*0.0102),0.9rem)] max-md:h-10 max-md:px-5 max-md:text-sm rounded-full bg-white text-black hover:bg-zinc-200 font-medium inline-flex items-center gap-2 transition-all duration-300 hover:scale-[1.02] hover:shadow-[0_0_32px_rgba(255,255,255,0.22)]">
								{@html icons.get("arrowTop", "size-4 rotate-180")}
								<span>Download</span>
							</a>
							<a
								href={REPO}
								target="_blank"
								rel="noreferrer"
								class="h-[clamp(2.15rem,calc(var(--frame-h)*0.056),2.75rem)] px-[clamp(1rem,calc(var(--frame-w)*0.015),1.35rem)] text-[clamp(0.75rem,calc(var(--frame-w)*0.0102),0.9rem)] max-md:h-10 max-md:px-5 max-md:text-sm rounded-full bg-white/8 hover:bg-white/14 border border-white/10 text-zinc-100 inline-flex items-center gap-2 transition-all duration-300 hover:scale-[1.02] hover:border-white/20">
								{@html icons.get("code", "size-4")}
								<span>View source</span>
							</a>
						</div>
					</div>
				</div>
			</div>
		</section>

		<div class="relative z-10 -mt-40 pt-40 pb-20 px-5 sm:px-8 lg:px-12" style="background: linear-gradient(to bottom, rgba(5, 5, 6, 0) 0%, rgba(5, 5, 6, 0.58) 72px, rgba(5, 5, 6, 0.92) 136px, #050506 196px);">
			<section id="features" class="relative max-w-6xl mx-auto pt-16 sm:pt-24 scroll-mt-24">
				<div use:reveal={0} class="mb-14 sm:mb-20 max-w-2xl">
					<h2 class="text-3xl sm:text-4xl lg:text-[44px] font-medium tracking-[-0.03em] leading-[1.08] text-white text-balance">
						Built for clarity, speed, and deep control.
					</h2>
					<p class="mt-4 text-base sm:text-[17px] text-zinc-300 leading-relaxed max-w-[54ch]">
						Every panel stays quiet until you need it — from inline image adjustments and Git state to storage analytics and direct LAN sharing.
					</p>
				</div>

				<div class="space-y-14 sm:space-y-20">
					<figure use:reveal={0}>
						<button type="button" onclick={() => openPreview(0)} class="group block w-full overflow-hidden rounded-2xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
							<img
								src={previews[0].src}
								alt={previews[0].title}
								loading="lazy"
								class="block w-full h-auto grayscale-[0.55] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.01]" />
						</button>
						<figcaption class="mt-5 flex flex-col sm:flex-row sm:items-baseline justify-between gap-2 sm:gap-8">
							<h3 class="text-base sm:text-lg font-medium text-white shrink-0">{previews[0].title}</h3>
							<p class="text-sm sm:text-[15px] text-zinc-300 leading-relaxed max-w-xl sm:text-right">{previews[0].description}</p>
						</figcaption>
					</figure>

					<div class="grid grid-cols-1 lg:grid-cols-[1fr_1.15fr] gap-9 items-start">
						<figure use:reveal={0}>
							<button type="button" onclick={() => openPreview(1)} class="group block w-full overflow-hidden rounded-2xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
								<img
									src={previews[1].src}
									alt={previews[1].title}
									loading="lazy"
									class="block w-full h-auto grayscale-[0.6] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.01]" />
							</button>
							<figcaption class="mt-4">
								<h3 class="text-base sm:text-lg font-medium text-white">{previews[1].title}</h3>
								<p class="mt-1.5 text-sm sm:text-[15px] text-zinc-300 leading-relaxed">{previews[1].description}</p>
							</figcaption>
						</figure>

						<div class="flex flex-col gap-9">
							<figure use:reveal={80}>
								<button type="button" onclick={() => openPreview(2)} class="group block w-full overflow-hidden rounded-2xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
									<img
										src={previews[2].src}
										alt={previews[2].title}
										loading="lazy"
										class="block w-full h-auto grayscale-[0.65] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.01]" />
								</button>
								<figcaption class="mt-3.5">
									<h3 class="text-base sm:text-lg font-medium text-white">{previews[2].title}</h3>
									<p class="mt-1 text-sm sm:text-[15px] text-zinc-300 leading-relaxed">{previews[2].description}</p>
								</figcaption>
							</figure>

							<figure use:reveal={140}>
								<button type="button" onclick={() => openPreview(3)} class="group block w-full overflow-hidden rounded-2xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
									<img
										src={previews[3].src}
										alt={previews[3].title}
										loading="lazy"
										class="block w-full h-auto grayscale-[0.65] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.01]" />
								</button>
								<figcaption class="mt-3.5">
									<h3 class="text-base sm:text-lg font-medium text-white">{previews[3].title}</h3>
									<p class="mt-1 text-sm sm:text-[15px] text-zinc-300 leading-relaxed">{previews[3].description}</p>
								</figcaption>
							</figure>
						</div>
					</div>

					<div class="grid grid-cols-1 md:grid-cols-2 gap-9 items-start">
						<figure use:reveal={0}>
							<button type="button" onclick={() => openPreview(4)} class="group block w-full overflow-hidden rounded-2xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
								<img
									src={previews[4].src}
									alt={previews[4].title}
									loading="lazy"
									class="block w-full h-auto grayscale-[0.7] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.01]" />
							</button>
							<figcaption class="mt-4">
								<h3 class="text-base sm:text-lg font-medium text-white">{previews[4].title}</h3>
								<p class="mt-1.5 text-sm sm:text-[15px] text-zinc-300 leading-relaxed">{previews[4].description}</p>
							</figcaption>
						</figure>

						<figure use:reveal={90}>
							<button type="button" onclick={() => openPreview(5)} class="group block w-full overflow-hidden rounded-2xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
								<img
									src={previews[5].src}
									alt={previews[5].title}
									loading="lazy"
									class="block w-full h-auto grayscale-[0.7] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.01]" />
							</button>
							<figcaption class="mt-4">
								<h3 class="text-base sm:text-lg font-medium text-white">{previews[5].title}</h3>
								<p class="mt-1.5 text-sm sm:text-[15px] text-zinc-300 leading-relaxed">{previews[5].description}</p>
							</figcaption>
						</figure>
					</div>

					<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-12 gap-8 items-start">
						<figure use:reveal={0} class="lg:col-span-5">
							<button type="button" onclick={() => openPreview(6)} class="group block w-full overflow-hidden rounded-2xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
								<img
									src={previews[6].src}
									alt={previews[6].title}
									loading="lazy"
									class="block w-full h-auto grayscale-[0.65] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.015]" />
							</button>
							<figcaption class="mt-4">
								<h3 class="text-base sm:text-lg font-medium text-white">{previews[6].title}</h3>
								<p class="mt-1.5 text-sm sm:text-[15px] text-zinc-300 leading-relaxed">{previews[6].description}</p>
							</figcaption>
						</figure>

						<figure use:reveal={80} class="lg:col-span-4">
							<button type="button" onclick={() => openPreview(7)} class="group block w-full overflow-hidden rounded-2xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
								<img
									src={previews[7].src}
									alt={previews[7].title}
									loading="lazy"
									class="block w-full h-auto grayscale-[0.65] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.015]" />
							</button>
							<figcaption class="mt-4">
								<h3 class="text-base sm:text-lg font-medium text-white">{previews[7].title}</h3>
								<p class="mt-1.5 text-sm sm:text-[15px] text-zinc-300 leading-relaxed">{previews[7].description}</p>
							</figcaption>
						</figure>

						<div class="md:col-span-2 lg:col-span-3 flex flex-col gap-8">
							<figure use:reveal={140}>
								<button type="button" onclick={() => openPreview(8)} class="group block w-full overflow-hidden rounded-xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
									<img
										src={previews[8].src}
										alt={previews[8].title}
										loading="lazy"
										class="block w-full h-auto grayscale-[0.65] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.02]" />
								</button>
								<figcaption class="mt-3">
									<h3 class="text-base font-medium text-white">{previews[8].title}</h3>
									<p class="mt-1 text-sm text-zinc-300 leading-relaxed">{previews[8].description}</p>
								</figcaption>
							</figure>

							<figure use:reveal={200}>
								<button type="button" onclick={() => openPreview(9)} class="group inline-block max-w-full overflow-hidden rounded-xl border border-white/[0.08] hover:border-white/[0.18] transition-colors duration-500 cursor-pointer bg-black">
									<img
										src={previews[9].src}
										alt={previews[9].title}
										loading="lazy"
										class="block w-[198px] max-w-full h-auto grayscale-[0.65] brightness-[0.96] transition-[filter,transform] duration-700 ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:grayscale-0 group-hover:brightness-100 group-hover:scale-[1.02]" />
								</button>
								<figcaption class="mt-3">
									<h3 class="text-base font-medium text-white">{previews[9].title}</h3>
									<p class="mt-1 text-sm text-zinc-300 leading-relaxed">{previews[9].description}</p>
								</figcaption>
							</figure>
						</div>
					</div>
				</div>
			</section>

			<section class="relative max-w-6xl mx-auto mt-24 sm:mt-32 pt-16 sm:pt-20 border-t border-white/[0.08]">
				<div use:reveal={0} class="flex flex-col md:flex-row md:items-end justify-between gap-8 pb-8 border-b border-white/[0.08]">
					<h2 class="text-2xl sm:text-3xl font-medium tracking-[-0.025em] text-white shrink-0">And more underneath.</h2>

					<div class="flex flex-wrap items-center gap-6" role="tablist" aria-label="Additional features">
						{#each featureGroups as group}
							<button
								type="button"
								role="tab"
								aria-selected={activeGroupId === group.id}
								onclick={() => (activeGroupId = group.id)}
								class="relative pb-2 text-sm sm:text-[15px] transition-colors cursor-pointer {activeGroupId === group.id ? 'text-white font-medium' : 'text-zinc-500 hover:text-zinc-200'}">
								{group.label}
								<span
									class="absolute inset-x-0 bottom-[-1px] h-[1px] bg-white transition-all duration-300 {activeGroupId === group.id ? 'opacity-100 scale-x-100' : 'opacity-0 scale-x-50'}"></span>
							</button>
						{/each}
					</div>
				</div>

				<div use:reveal={80} class="min-h-[280px]">
					{#key activeGroup.id}
						<div class="divide-y divide-white/[0.07]">
							{#each activeGroup.items as item, i}
								<div class="tab-item py-6 flex flex-col sm:flex-row sm:items-baseline justify-between gap-2 sm:gap-10" style="--ti: {i * 55}ms;">
									<h3 class="text-base sm:text-[17px] font-medium text-white shrink-0">{item.name}</h3>
									<p class="text-sm sm:text-[15px] text-zinc-300 leading-relaxed max-w-xl sm:text-right">{item.detail}</p>
								</div>
							{/each}
						</div>
					{/key}
				</div>
			</section>

			<section id="download" class="relative max-w-6xl mx-auto mt-24 sm:mt-32 pt-16 sm:pt-20 pb-8 border-t border-white/[0.08] scroll-mt-24">
				<div use:reveal={0} class="flex flex-col md:flex-row md:items-end justify-between gap-8 pb-8 border-b border-white/[0.08]">
					<div>
						<h2 class="text-3xl sm:text-4xl font-medium tracking-[-0.03em] text-white">Get Cavira Files.</h2>
						<p class="mt-3 text-sm sm:text-[15px] text-zinc-300 max-w-[46ch] leading-relaxed">
							Choose your preferred install method for Linux or Windows.
						</p>
					</div>

					<div class="flex flex-wrap items-center gap-5 sm:gap-6" role="tablist" aria-label="Install methods">
						{#each downloadOptions as option}
							<button
								type="button"
								role="tab"
								aria-selected={activeDownloadId === option.id}
								onclick={() => (activeDownloadId = option.id)}
								class="relative pb-2 text-sm sm:text-[15px] transition-colors cursor-pointer {activeDownloadId === option.id ? 'text-white font-medium' : 'text-zinc-500 hover:text-zinc-200'}">
								{option.label}
								<span
									class="absolute inset-x-0 bottom-[-1px] h-[1px] bg-white transition-all duration-300 {activeDownloadId === option.id ? 'opacity-100 scale-x-100' : 'opacity-0 scale-x-50'}"></span>
							</button>
						{/each}
					</div>
				</div>

				<div use:reveal={80} class="pt-8">
					{#key activeDownload.id}
						<div class="tab-item flex flex-col gap-6" style="--ti: 0ms;">
							{#if activeDownload.command}
								<div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 rounded-2xl border border-white/[0.09] bg-[#0a0a0c] px-5 py-4">
									<code class="font-mono text-xs sm:text-sm text-zinc-200 break-all">{activeDownload.command}</code>
									<div class="shrink-0">
										<Copy data={activeDownload.command} />
									</div>
								</div>
							{/if}

							<div class="flex flex-col sm:flex-row sm:items-center justify-between gap-5">
								<p class="text-sm sm:text-[15px] text-zinc-300 leading-relaxed max-w-xl">{activeDownload.note}</p>
								<div class="flex flex-wrap items-center gap-3 shrink-0">
									<a
										href={activeDownload.href}
										target="_blank"
										rel="noreferrer"
										class="h-10 px-5 rounded-full bg-white text-black hover:bg-zinc-200 text-sm font-medium inline-flex items-center gap-2 transition-colors">
										<span>{activeDownload.actionLabel}</span>
										{@html icons.get("arrowTop", "size-3.5 rotate-45")}
									</a>
									<a
										href={RELEASES}
										target="_blank"
										rel="noreferrer"
										class="h-10 px-5 rounded-full border border-white/[0.12] bg-white/[0.04] hover:bg-white/[0.09] text-zinc-200 text-sm inline-flex items-center gap-2 transition-colors">
										<span>All releases</span>
									</a>
								</div>
							</div>
						</div>
					{/key}
				</div>
			</section>
		</div>
	</main>

	<footer class="relative z-10 bg-[#050506] border-t border-white/[0.08] px-5 sm:px-8 lg:px-12 py-10">
		<div class="max-w-6xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-4 text-sm text-zinc-400">
			<div class="flex items-center gap-2.5">
				<img src="/assets/files.svg" alt="Cavira Files" class="size-4 object-contain opacity-90" />
				<span class="text-zinc-200 font-medium">Cavira Files</span>
				<span class="text-zinc-700">·</span>
				<span>MIT License</span>
			</div>
			<div class="flex flex-wrap items-center justify-center gap-6">
				<a href="#features" class="hover:text-white transition-colors">Features</a>
				<a href="#download" class="hover:text-white transition-colors">Download</a>
				<a href={DISCORD} target="_blank" rel="noreferrer" class="hover:text-white transition-colors">Discord</a>
				<a href={REPO} target="_blank" rel="noreferrer" class="hover:text-white transition-colors">GitHub</a>
			</div>
		</div>
	</footer>

	{#if activePreview}
		<div
			class="fixed inset-0 z-[100] flex items-center justify-center bg-[#050506]/90 backdrop-blur-2xl p-4 sm:p-8"
			role="dialog"
			aria-modal="true"
			aria-label={activePreview.title}>
			<button type="button" aria-label="Close preview" onclick={closePreview} class="absolute inset-0 cursor-default"></button>
			<div class="relative z-10 w-full max-w-5xl flex flex-col gap-4 rounded-[22px] border border-white/[0.1] bg-[#08080a] p-4 sm:p-6 shadow-2xl shadow-black">
				<div class="flex items-center justify-between gap-4">
					<h3 class="text-sm sm:text-base font-medium text-white truncate">{activePreview.title}</h3>
					<div class="flex items-center gap-2 shrink-0">
						<button
							type="button"
							aria-label="Previous preview"
							onclick={() => stepPreview(-1)}
							class="size-8 rounded-full border border-white/[0.1] bg-white/[0.04] hover:bg-white/[0.1] text-zinc-200 flex items-center justify-center transition-colors cursor-pointer">
							{@html icons.get("chevronRight", "size-4 rotate-180")}
						</button>
						<button
							type="button"
							aria-label="Next preview"
							onclick={() => stepPreview(1)}
							class="size-8 rounded-full border border-white/[0.1] bg-white/[0.04] hover:bg-white/[0.1] text-zinc-200 flex items-center justify-center transition-colors cursor-pointer">
							{@html icons.get("chevronRight", "size-4")}
						</button>
						<button
							type="button"
							aria-label="Close preview"
							onclick={closePreview}
							class="size-8 rounded-full border border-white/[0.1] bg-white/[0.04] hover:bg-white/[0.1] text-zinc-200 flex items-center justify-center transition-colors cursor-pointer">
							{@html icons.get("cross", "size-4")}
						</button>
					</div>
				</div>

				<div class="flex items-center justify-center rounded-[14px] bg-[#040405] border border-white/[0.06] p-3 sm:p-5 max-h-[70svh] overflow-hidden">
					<img src={activePreview.src} alt={activePreview.title} class="block max-w-full max-h-[62svh] w-auto h-auto rounded-lg object-contain" />
				</div>

				<div class="px-1">
					<p class="text-sm sm:text-[15px] text-zinc-300 leading-relaxed">{activePreview.description}</p>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.files-page {
		--frame-w: min(93vw, calc(91svh * 1354 / 716));
		--frame-h: calc(var(--frame-w) * 716 / 1354);
		--pane-dx: calc(var(--frame-w) * 0.0975);
		--pane-dy: calc(var(--frame-h) * 0.067);
	}

	.ambient-orb-primary {
		background: radial-gradient(circle, rgba(255, 255, 255, 0.055) 0%, rgba(161, 161, 170, 0.028) 45%, transparent 72%);
		animation: ambient-breathe 14s ease-in-out infinite;
	}

	.ambient-orb-secondary {
		background: radial-gradient(circle, rgba(148, 163, 184, 0.065) 0%, transparent 68%);
		animation: ambient-drift-a 18s ease-in-out infinite;
	}

	.ambient-orb-accent {
		background: radial-gradient(circle, rgba(52, 211, 153, 0.04) 0%, rgba(255, 255, 255, 0.02) 45%, transparent 70%);
		animation: ambient-drift-b 20s ease-in-out infinite;
	}

	@keyframes ambient-breathe {
		0%,
		100% {
			transform: scale(1);
			opacity: 0.85;
		}
		50% {
			transform: scale(1.08);
			opacity: 1;
		}
	}

	@keyframes ambient-drift-a {
		0%,
		100% {
			transform: translate(0, 0) scale(1);
		}
		50% {
			transform: translate(4%, -5%) scale(1.1);
		}
	}

	@keyframes ambient-drift-b {
		0%,
		100% {
			transform: translate(0, 0) scale(1);
		}
		50% {
			transform: translate(-5%, 4%) scale(1.08);
		}
	}

	.tab-item {
		animation: tab-blur-in 520ms cubic-bezier(0.16, 1, 0.3, 1) both;
		animation-delay: var(--ti, 0ms);
	}

	@keyframes tab-blur-in {
		from {
			opacity: 0;
			transform: translateY(10px);
			filter: blur(10px);
		}
		to {
			opacity: 1;
			transform: translateY(0);
			filter: blur(0px);
		}
	}

	@media (prefers-reduced-motion: reduce) {
		.tab-item {
			animation: none;
		}
	}

	:global([data-reveal="true"]) {
		opacity: 0;
		transform: translateY(22px);
		filter: blur(8px);
		transition:
			opacity 800ms cubic-bezier(0.16, 1, 0.3, 1),
			transform 850ms cubic-bezier(0.16, 1, 0.3, 1),
			filter 800ms cubic-bezier(0.16, 1, 0.3, 1);
	}

	:global([data-reveal="true"][data-revealed="true"]) {
		opacity: 1;
		transform: translateY(0);
		filter: blur(0px);
	}

	.bg-frame-scroll {
		transform: translate(-50%, -50%) scale(var(--frame-scale));
	}

	.bg-frame-img {
		-webkit-mask-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1354 716' preserveAspectRatio='none'%3E%3Crect width='1354' height='716' fill='white'/%3E%3Crect x='272' y='143' width='1074' height='526' fill='black'/%3E%3C/svg%3E");
		mask-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1354 716' preserveAspectRatio='none'%3E%3Crect width='1354' height='716' fill='white'/%3E%3Crect x='272' y='143' width='1074' height='526' fill='black'/%3E%3C/svg%3E");
		-webkit-mask-size: 100% 100%;
		mask-size: 100% 100%;
		-webkit-mask-repeat: no-repeat;
		mask-repeat: no-repeat;
	}

	.hero-content-layer {
		transform: translate(calc(-50% + var(--pane-dx) * (1 - var(--glide))), calc(-50% + var(--pane-dy) * (1 - var(--glide)))) scale(var(--content-scale));
	}

	@media (max-width: 767px) {
		.files-page {
			--pane-dx: 0px;
			--pane-dy: 0px;
			--frame-w: 94vw;
			--frame-h: calc(94vw * 716 / 1354);
		}

		.bg-frame-scroll {
			transform: translate(-50%, 0) scale(var(--frame-scale));
		}

		.hero-content-layer {
			transform: translate(-50%, -62%) scale(var(--content-scale));
		}
	}
</style>
