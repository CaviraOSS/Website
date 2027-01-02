<script>
	import Lenis from "lenis";
	import "lenis/dist/lenis.css";
	import Cursor from "$lib/includes/Cursor.svelte";

	let showAll = $state(false);
	let activeDivision = $state("ALL");
	let hoveredDivision = $state(null);
	let headingEl = $state(null);
	let visibleWords = $state(0);

	const statement = "We are devoted to building open, reliable tools that support the development of intelligent systems and help shape the future of technology.";
	const words = statement.split(" ");

	const primaryLinks = [
		{ label: "Open Source", href: "https://github.com/CaviraOSS", tag: "OSS" },
		{ label: "Commercial Tools", href: "https://builtbybit.com/creators/cavira.551679/", tag: "LABS" },
		{ label: "Direct Inquiries", href: "mailto:hi@cavira.app", tag: "Contact" },
	];

	const projects = [
		{ year: 2026, name: "Files", division: "OSS", type: "Productivity", link: "/projects/files" },
		{ year: 2026, name: "Akashic", division: "OSS", type: "AI, OSINT, OPSEC", link: "https://github.com/CaviraOSS/Akashic" },
		{ year: 2026, name: "Minecraft Manager", division: "LABS", type: "Productivity" },
		{ year: 2025, name: "LongMemory", division: "OSS", type: "AI Research", link: "/projects/longmemory" },
		{ year: 2025, name: "PageLM", division: "OSS", type: "AI, EdTech", link: "https://github.com/CaviraOSS/PageLM" },
		{ year: 2024, name: "Aternity", division: "LABS", type: "Productivity" },
		{ year: 2024, name: "SonarX", division: "LABS", type: "Cybersecurity" },
		{ year: 2024, name: "IdleStop", division: "LABS", type: "Productivity" },
		{ year: 2024, name: "MOTD", division: "LABS", type: "Productivity" },
		{ year: 2024, name: "Admin Logs", division: "LABS", type: "Productivity" },
		{ year: 2024, name: "Subdomains Manager", division: "LABS", type: "Productivity" },
	];

	let filteredProjects = $derived(activeDivision === "ALL" ? projects : projects.filter((p) => p.division === activeDivision));

	let shouldClamp = $derived(!showAll && filteredProjects.length > 4);

	$effect(() => {
		if (typeof window === "undefined") return;

		let lenis = null;
		let streamTimer = null;
		let started = false;

		const startStream = () => {
			if (started) return;
			started = true;
			let i = 0;
			const tick = () => {
				i += 1;
				visibleWords = i;
				if (i < words.length) {
					const delay = i % 5 === 0 ? 95 : 52;
					streamTimer = window.setTimeout(tick, delay);
				}
			};
			streamTimer = window.setTimeout(tick, 120);
		};

		const syncLenis = () => {
			const hasOverflow = document.documentElement.scrollHeight > window.innerHeight + 1;
			if (hasOverflow && !lenis) {
				lenis = new Lenis({
					autoRaf: true,
					duration: 1.1,
					easing: (t) => Math.min(1, 1.001 - Math.pow(2, -10 * t)),
					smoothWheel: true,
				});
			} else if (!hasOverflow && lenis) {
				lenis.destroy();
				lenis = null;
			}
		};

		const observer = new ResizeObserver(syncLenis);
		observer.observe(document.documentElement);

		const io = new IntersectionObserver(
			(entries) => {
				if (entries.some((e) => e.isIntersecting)) {
					startStream();
					io.disconnect();
				}
			},
			{ threshold: 0.1 },
		);

		if (headingEl) {
			io.observe(headingEl);
		} else {
			startStream();
		}

		syncLenis();
		window.addEventListener("resize", syncLenis, { passive: true });

		return () => {
			if (streamTimer) window.clearTimeout(streamTimer);
			io.disconnect();
			observer.disconnect();
			lenis?.destroy();
			window.removeEventListener("resize", syncLenis);
		};
	});

	function setDivision(div) {
		activeDivision = div;
		showAll = false;
	}
</script>

<Cursor />

<div class="min-h-dvh w-full overflow-x-clip bg-[#050505] text-neutral-100 antialiased selection:bg-white selection:text-black">
	<main class="mx-auto w-full max-w-6xl px-6 py-16 md:py-24">
		<header class="flex items-baseline justify-between border-b border-white/[0.11] pb-5">
			<span class="text-xl font-medium text-white">Cavira</span>
			<span class="text-xs tracking-[0.28em] text-neutral-300">MMXXV</span>
		</header>

		<div class="border-b border-white/[0.11] py-10 md:py-14">
			<h1 bind:this={headingEl} aria-label={statement} class="max-w-4xl text-2xl font-normal leading-[1.22] tracking-[-0.025em] text-white sm:text-3xl md:text-[2.35rem]">
				{#each words as word, idx}
					{@const revealed = idx < visibleWords}
					<span aria-hidden="true" class="inline-block transition-[filter,opacity,transform] duration-500 ease-out {revealed ? 'opacity-100 blur-0 translate-y-0' : 'opacity-0 blur-[7px] translate-y-1'}">
						{word}
					</span>
					{#if idx < words.length - 1}
						<span aria-hidden="true"> </span>
					{/if}
				{/each}
			</h1>
		</div>

		<div class="mt-12 grid grid-cols-1 items-start gap-12 md:grid-cols-12 md:gap-10">
			<section class="md:col-span-9" aria-labelledby="projects-heading">
				<div class="mb-5 flex items-center justify-between gap-4">
					<h2 id="projects-heading" class="text-[11px] uppercase tracking-[0.24em] text-neutral-300">Projects</h2>

					<div role="tablist" aria-label="Filter projects" class="flex items-center gap-4 text-[11px] uppercase tracking-[0.2em]">
						{#each ["ALL", "OSS", "LABS"] as div}
							<button type="button" role="tab" aria-selected={activeDivision === div} onclick={() => setDivision(div)} class="cursor-pointer pb-0.5 transition-colors {activeDivision === div ? 'border-b border-white text-white' : 'text-neutral-400 hover:text-neutral-100'}">
								{div}
							</button>
						{/each}
					</div>
				</div>

				<div class="relative">
					<div
						class="grid grid-cols-1 border-t border-l border-white/[0.11] sm:grid-cols-2 lg:grid-cols-3 {shouldClamp ? 'max-h-[14.25rem] overflow-hidden' : ''}"
						style={shouldClamp ? "mask-image: linear-gradient(to bottom, #000 0%, #000 62%, rgba(0,0,0,0.28) 88%, transparent 100%); -webkit-mask-image: linear-gradient(to bottom, #000 0%, #000 62%, rgba(0,0,0,0.28) 88%, transparent 100%);" : undefined}>
						{#each filteredProjects as project, idx (project.name)}
							{@const dimmed = hoveredDivision && hoveredDivision !== project.division}
							{@const hasInternalLink = Boolean(project.link?.startsWith("/"))}
							{#if project.link}
								<a
									href={project.link}
									target={project.link.startsWith("http") ? "_blank" : undefined}
									rel={project.link.startsWith("http") ? "noopener noreferrer" : undefined}
									class="group relative flex min-h-[8.5rem] flex-col justify-between border-r border-b border-white/[0.11] p-5 transition-colors duration-200 focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-white/60 {hasInternalLink
										? 'bg-white/[0.045] hover:bg-white/[0.075]'
										: 'bg-[#050505] hover:bg-white/[0.035]'} {dimmed ? 'opacity-40' : 'opacity-100'}">
									{#if hasInternalLink}
										<span aria-hidden="true" class="absolute inset-y-0 left-0 w-[2px] bg-white/80"></span>
									{/if}

									<div class="flex items-baseline justify-between gap-3">
										<div class="flex items-baseline gap-2.5">
											<span class="font-mono text-[10px] tabular-nums text-neutral-400">
												{String(idx + 1).padStart(2, "0")}
											</span>
											<h3 class="text-sm font-normal tracking-[-0.01em] text-white">
												{project.name}
											</h3>
										</div>
										<span class="font-mono text-[11px] tabular-nums text-neutral-300">
											{project.year}
										</span>
									</div>

									<div class="mt-6 flex items-end justify-between">
										<p class="text-xs text-neutral-300">
											<span class="text-white">{project.division}</span>
											<span class="mx-1.5 text-neutral-500">/</span>
											{project.type}
										</p>
										<span class="text-xs text-neutral-200 transition-transform duration-200 group-hover:translate-x-1 group-hover:text-white"> → </span>
									</div>
								</a>
							{:else}
								<article class="flex min-h-[8.5rem] flex-col justify-between border-r border-b border-white/[0.11] bg-[#050505]/80 p-5 transition-opacity duration-200 {dimmed ? 'opacity-40' : 'opacity-100'}">
									<div class="flex items-baseline justify-between gap-3">
										<div class="flex items-baseline gap-2.5">
											<span class="font-mono text-[10px] tabular-nums text-neutral-500">
												{String(idx + 1).padStart(2, "0")}
											</span>
											<h3 class="text-sm font-normal tracking-[-0.01em] text-neutral-200">
												{project.name}
											</h3>
										</div>
										<span class="font-mono text-[11px] tabular-nums text-neutral-400">
											{project.year}
										</span>
									</div>

									<div class="mt-6">
										<p class="text-xs text-neutral-400">
											<span class="text-neutral-300">{project.division}</span>
											<span class="mx-1.5 text-neutral-600">/</span>
											{project.type}
										</p>
									</div>
								</article>
							{/if}
						{/each}
					</div>

					{#if shouldClamp}
						<div aria-hidden="true" class="pointer-events-none absolute inset-x-0 bottom-0 h-14 bg-gradient-to-t from-[#050505]/85 to-transparent backdrop-blur-[1.5px]"></div>
					{/if}
				</div>

				{#if filteredProjects.length > 4}
					<div class="mt-5 flex items-center justify-between">
						<button type="button" aria-expanded={showAll} onclick={() => (showAll = !showAll)} class="cursor-pointer text-[11px] uppercase tracking-[0.22em] text-neutral-200 transition-colors hover:text-white">
							{showAll ? "Show less" : "Show more"}
						</button>
						<span class="font-mono text-[11px] tabular-nums text-neutral-400">
							{showAll ? filteredProjects.length : `${filteredProjects.length} items`}
						</span>
					</div>
				{/if}
			</section>

			<nav class="md:col-span-3 md:border-l md:border-white/[0.11] md:pl-8" aria-label="Primary links">
				<h2 class="text-[11px] uppercase tracking-[0.24em] text-neutral-300">Index</h2>
				<ul class="mt-5 divide-y divide-white/[0.11] border-y border-white/[0.11]">
					{#each primaryLinks as link}
						<li>
							<a
								href={link.href}
								target={link.href.startsWith("http") ? "_blank" : undefined}
								rel={link.href.startsWith("http") ? "noopener noreferrer" : undefined}
								onmouseenter={() => {
									if (link.tag === "OSS" || link.tag === "LABS") hoveredDivision = link.tag;
								}}
								onmouseleave={() => {
									hoveredDivision = null;
								}}
								class="group flex items-center justify-between py-3.5 text-sm text-neutral-100 transition-colors hover:text-white">
								<span>{link.label}</span>
								<span class="font-mono text-[10px] tracking-[0.16em] text-neutral-400 transition-colors group-hover:text-white">
									{link.tag} ↗
								</span>
							</a>
						</li>
					{/each}
				</ul>
			</nav>
		</div>
	</main>
</div>