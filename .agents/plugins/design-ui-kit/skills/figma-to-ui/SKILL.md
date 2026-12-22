---
name: figma-to-ui
description: >-
  Translates Figma PNG screen designs stored in figma/design/ into modern, responsive
  Next.js components styled strictly with pure Tailwind CSS (zero external UI libraries)
  and Light, Dark, and System theme support. Use whenever implementing or updating a UI
  page or major component.
---

# Figma PNG to Pure Tailwind Next.js UI Workflow

## 1. Inspect Source Designs
1. List files in [`figma/design/`](../../../../figma/design/README.md) and locate the matching `-light.png` and `-dark.png` images for the target screen.
2. Open and visually inspect the PNG images with `read_file` to study layout hierarchy, grid structure, sidebar/topbar layout, card spacing, border radii, typography, and accent colors.
3. Cross-check against [`docs/DESIGN_SYSTEM.md`](../../../../docs/DESIGN_SYSTEM.md) and [`docs/FEATURES_AND_UX.md`](../../../../docs/FEATURES_AND_UX.md).

## 2. Build Strictly with Pure Tailwind CSS (Zero UI Libraries)
- **Never** install or use `shadcn/ui`, Radix UI, MUI, Chakra, AntD, Mantine, DaisyUI, or Headless UI.
- Reuse or build clean, accessible custom React primitives in `apps/web/src/components/ui/` styled exclusively with Tailwind CSS utility classes and semantic CSS variables (`bg-background`, `bg-card`, `text-foreground`, `text-muted-foreground`, `border-border`, `bg-primary`, `bg-ai-accent`).
- Build responsive Flex/Grid layouts (`1440px` desktop, `1024px` laptop, `390px` mobile).
- Keep Server Components as the default; isolate interactive controls (`"use client"`) cleanly.

## 3. Mandatory BYOK & Zero-AI UI Elements
- Visually separate free Zero-AI actions (primary/neutral styling) from opt-in BYOK AI actions (`--ai-accent` + sparkle icon + active model pill).
- Include `<AiDisclaimerBanner />` on Settings & AI drawers reminding users their own API key is doing the work.
- Include `<AiLiveModelStatus />` showing live active model name + failover transitions.

## 4. Verify Before Finishing
- Confirm `package.json` contains **zero** external UI component libraries.
- Run `npm run typecheck && npm run lint && npm run build`.
- Visually verify the built screen in **Light**, **Dark**, and **System** modes side-by-side against the `figma/design/` PNGs.
