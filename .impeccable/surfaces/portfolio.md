# Surface Brief: hare's portfolio

## Scope & Mode

Single-page portfolio (Experience mode) — the work leads from the first viewport; the interface recedes.

## Audience, Job, Action, Proof, Constraints

- **Audience:** Tech community & peers — developers, researchers, AI enthusiasts
- **Job:** Explore hare's projects, understand technical depth, follow the practice
- **Action:** Navigate project tree → inspect telemetry → open code/demo/write-up
- **Proof:** Living project data (commit sparklines, language breakdowns, dependency graphs, activity logs) — the dashboard shows the practice breathing
- **Constraints:** <100ms TTFB, <200KB transfer, works offline, no JS required for core content, accessible by default, no tracking

## Direction Contract

### THESIS

A living technical dashboard where projects are observable systems — real-time streams, sparklines, heatmaps, and log tails that reveal depth on approach. The portfolio is an observability surface for hare's practice. It refuses the category-standard hero + card grid; the work is the dashboard.

### OWN-WORLD

**Palette:** Deep charcoal (#0d1117) ground, terminal green (#3fb950) as primary signal, amber (#d29922) for warnings/attention, muted cyan (#58a6ff) for secondary data, subtle grid lines (#21262d). Monochrome-first with semantic color only where data demands it.

**Materials:** Code-editor dark mode aesthetic: monospace grids, syntax-token coloring, minimap density, inline diff markers. Data viz primitives: sparklines, micro-heatmaps, log-stream textures. No decorative illustrations — every visual element is a readable signal.

**Typography:** Monospace for data (JetBrains Mono, SF Mono, Fira Code, system monospace), a quiet grotesk for UI labels (system UI stack). No display faces — the code editor is the type system.

**Components:** Navigable file tree (left), telemetry panel (right), inline modal overlays for detail views, keyboard-first interaction (arrows, Enter, Escape).

### STORY

The visitor lands on the systems view — a live dashboard of hare's practice. The left column is a project tree with status badges (active, archived, experimental). The right column shows the selected project's telemetry: commit frequency sparkline, language breakdown donut, dependency graph thumbnail, recent activity log tail. No hero copy, no introduction — the tree is the navigation. Clicking a project expands its telemetry; drilling in opens code, demo, or write-up via inline modals that preserve the dashboard context. The visitor understands: this is a practitioner's workspace, not a marketing page. They believe: the work speaks through its own signals. They do: explore, drill, follow links to source.

### FIRST VIEWPORT

**Exact composition at 1440×900:**

- **Left column (35%):** Project tree — `hare/` root with folders: `systems/`, `ai/`, `tools/`, `writing/`. Each project node shows: name, status badge (● active ● archived ● experimental), last commit relative time, language tag. Keyboard focus ring visible. Tree is navigable with arrow keys.

- **Right column (65%):** Telemetry panel for selected project (first project auto-selected). Top row: project name + status + primary language. Three metric cards: commit frequency sparkline (30-day), language breakdown (mini donut), dependency count. Below: activity log tail — last 10 events (commits, releases, deploys) with timestamps, message, hash links. All in monospace, syntax-token colored.

- **No hero, no headline, no CTA.** The tree + panel IS the first viewport.

- **Primary action:** Click/Enter on a project node → telemetry updates. No separate action button.

### FORM

Assigned direction from roll: **Observability Dashboard** (index 6 of 7 grounded directions). Seed reference: `seed:b2946f7f4da6101e`.

Raises incorporated:
- From cyworld-minihompy-room: Projects as furnishable items in your technical workspace
- From design-canon-riley-moire-gallery: Optical depth — reveals more on closer inspection (hover, focus, zoom)
- From clay-ceramics-fracture-raku-smoke-flash: Show the firing (commit logs, failed builds, iteration) as readable texture

### FINISH

Unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance.

## Unresolved Decisions

- Real project data source: static JSON vs. GitHub API at build time
- Whether to include a "live" indicator for actively maintained projects
- Mobile tree/panel layout: stacked or collapsible drawer