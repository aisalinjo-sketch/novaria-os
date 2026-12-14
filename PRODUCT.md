# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Stack

static HTML/CSS (delegated: chosen for performance, simplicity, and zero-dependency deployment; a portfolio showcase needs no framework overhead)

## Users

Primary: Tech community & peers — developers, researchers, AI enthusiasts who want to follow hare's work, explore projects, and understand technical depth.

## Product Purpose

A personal portfolio for "hare" — an AI and tech enthusiast — to showcase projects, experiments, and technical capabilities. Success means visitors leave with a clear sense of hare's technical range, curiosity, and craft; the work speaks for itself without forced narrative.

## Positioning

Not a typical "AI persona" portfolio — this is a practitioner's showcase. The differentiator: genuine technical work (code, experiments, systems) presented with the same care hare applies to the work itself. No generated fluff, no vague claims.

## Operating Context

Visitors arrive from GitHub, social links, or direct sharing. They scan for: what hare has built, what tools/stacks appear, how deep the work goes. The portfolio must load instantly, work offline, and reward deeper exploration with substance (code links, live demos, technical detail).

## Capabilities and Constraints

- Content: Projects, experiments, writing, possibly talks/demos
- No CMS — content lives in code (markdown/data files) for version control and portability
- Must be fast: <100ms TTFB, <200KB total transfer
- Accessible by default (semantic HTML, proper contrast, keyboard navigation)
- No tracking, no cookies, no third-party scripts
- Deployable to any static host (Netlify, Vercel, Cloudflare Pages, GitHub Pages)

## Brand Commitments

- Name: "hare" (lowercase, as provided)
- Identity: AI, tech enthusiast — the work defines the identity, not a tagline
- Voice: Direct, technically precise, lightly playful without being cute
- No fabricated testimonials, metrics, or social proof

## Evidence on Hand

- No existing project assets provided — portfolio starts from scratch
- Future work must not fabricate projects, metrics, or collaborations
- Real code repositories and live demos will be linked when available

## Product Principles

1. **Work first** — The projects are the hero; the site recedes
2. **Technical honesty** — Show code, admit constraints, link to source
3. **Speed as respect** — Fast load, no bloat, works everywhere
4. **Craft in the details** — Typography, motion, interaction quality match the work shown
5. **Durable over trendy** — Stack and design choices that age well

## Accessibility & Inclusion

- WCAG 2.1 AA baseline
- Semantic HTML, logical heading order, focus management
- Respects `prefers-reduced-motion`, `prefers-color-scheme`
- Works without JavaScript (progressive enhancement)