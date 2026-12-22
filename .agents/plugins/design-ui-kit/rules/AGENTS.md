# UI, Pure Tailwind CSS & Figma PNG Handoff Rules

1. Always visually inspect `figma/design/` for matching screen **PNG** images (`read_file`) before building or modifying any UI screen, and follow those visual designs closely.
2. **Pure Tailwind CSS ONLY — zero third-party UI component libraries.** Never install or import `shadcn/ui`, Radix UI, MUI, Chakra UI, AntD, Mantine, DaisyUI, or Headless UI. Build clean, accessible custom React components under `apps/web/src/components/ui/` using Tailwind CSS utilities only.
3. Support **Light, Dark, and System** themes (`next-themes`) on every component using semantic CSS variables from `docs/DESIGN_SYSTEM.md` — never hardcode raw light-only colors.
4. Keep the live CV Preview paper clean white (printable PDF fidelity) even in Dark Mode, framed cleanly in a dark surface container.
5. Every AI action button, progress state, failover toast, and result card must use `<AiActionButton />`, `<AiLiveModelStatus />`, and `<AiDisclaimerBanner />` so users always see the exact active model name and are reminded it runs on **their own API key (not the app's AI)**.
