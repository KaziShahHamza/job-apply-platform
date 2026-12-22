# Design System & UI Guidelines — Job Apply Platform

This document defines the modern visual language, **Pure Tailwind CSS (Zero UI Libraries)** standard, **Dark / Light / System** theme architecture, **User-API / Active-Model Attribution** components, and the **Figma PNG-first** implementation workflow.

---

## 1. Pure Tailwind CSS Rule & Figma-First Workflow (`figma/design/`)

### Strict Zero-UI-Library Policy
- Build **100% of UI components with pure Tailwind CSS** and custom, accessible React components under `apps/web/src/components/ui/` (Button, Card, Input, Textarea, Select, Modal/Dialog, Tabs, Badge, Switch, Toast, Dropdown).
- **Do NOT install or use any third-party UI component libraries** (`shadcn/ui`, Radix UI, MUI, Chakra UI, Ant Design, Mantine, DaisyUI, Headless UI, etc.).
- Keep components lightweight, cleanly typed, keyboard-accessible (`Escape`, `Tab`, `aria-*`), and faithful to the Figma PNGs.

### Figma PNG Handoff Process
Before building any UI page or complex component:
1. Check [`figma/design/`](../figma/design/README.md) for the matching screen PNG image(s) (Light & Dark variants) and inspect them directly via `read_file`.
2. Match the layout proportions, spacing rhythm, card hierarchy, typography scale, borders, and accent usage from the PNG designs.
3. Map colors strictly to **semantic CSS custom properties** — never hardcode raw hex values into component classes.
4. Verify the built page side-by-side against the Figma PNGs in both **Light** and **Dark** modes across desktop (`1440px`), laptop (`1280px`), and mobile (`390px`) viewports.

---

## 2. Theme Architecture (Light / Dark / System)

- Powered by **`next-themes`** (`attribute="class"`, `defaultTheme="system"`, `enableSystem`, `disableTransitionOnChange`).
- Root `<html>` includes `suppressHydrationWarning` to prevent React hydration mismatch and eliminate Flash of Unstyled Theme (FOUC).
- Theme toggle is accessible in:
  1. Top navigation bar (3-state popover or segmented toggle: `Light` | `Dark` | `System`).
  2. Settings → Appearance panel.

### Semantic Design Tokens (Tailwind + CSS Variables)

All colors use semantic CSS variables in `apps/web/src/app/globals.css`:

| Token | Role | Light Mode Direction | Dark Mode Direction |
| :--- | :--- | :--- | :--- |
| `--background` | Main app canvas | Crisp cool off-white (`#FAFAFC`) | Deep slate/zinc (`#090B10`) |
| `--card` / `--surface` | Elevated panels & cards | Pure white (`#FFFFFF`) | Layered charcoal (`#11141C`) |
| `--foreground` | Primary readable text | Deep ink (`#0F172A`) | Soft crisp white (`#F4F6FA`) |
| `--muted-foreground` | Secondary metadata & labels | Slate gray (`#526071`) | Muted cool gray (`#94A3B8`) |
| `--border` | Subtle structural dividers | Hairline cool gray (`#E2E8F0`) | Subtle translucent slate (`#1E2533`) |
| `--primary` | Primary CTA & active nav | Modern indigo/cobalt (`#4F46E5`) | Luminous indigo (`#6366F1`) |
| `--success` | Matched skills / high score | Emerald (`#059669`) | Bright emerald (`#10B981`) |
| `--warning` | Missing skills / cooldown | Amber (`#D97706`) | Warm amber (`#F59E0B`) |
| `--destructive` | Errors / invalid key | Rose/Red (`#DC2626`) | Soft crimson (`#EF4444`) |
| `--ai-accent` | Opt-in BYOK AI buttons only | Violet gradient tint (`#7C3AED`) | Soft violet glow (`#8B5CF6`) |

> **Rule**: Reserve `--ai-accent` strictly for opt-in BYOK AI actions so users can distinguish **free zero-AI actions** from **user-API AI actions** at a glance.

---

## 3. Typography & Visual Rhythm

- **UI Sans**: `Inter` or `Plus Jakarta Sans` (via `next/font/google`) — clean, high legibility for dashboards, tables, and forms.
- **Monospace**: `JetBrains Mono` — used for match score numbers, model identifiers (`gemini-2.5-flash`), API key hints (`...8f2a`), and skill counts.
- **CV Preview Serif / Academic**: Clean LaTeX-inspired font stack (`Computer Modern` / `Source Serif 4` / `Inter` depending on selected template) isolated inside the CV preview paper container (the CV paper itself always renders as a clean white printable sheet even in Dark Mode so users see true PDF output!).
- **Spacing & Radius**: Generous whitespace, `rounded-xl` cards (`12px`), `rounded-lg` buttons/inputs (`8px`), subtle `1px` borders over heavy drop shadows.

---

## 4. Mandatory BYOK User-API & Active-Model UI Components

To fulfill the **Multi-LLM Failover & User-API Attribution Rule**, every AI touchpoint must use these standardized components:

### `<AiDisclaimerBanner />` (Shown in Settings & AI Drawers)
> *"Powered by **your own API key** — this platform does not run or bill its own AI. Requests are sent directly using your configured priority keys."*

### `<AiActionButton />` (Used for every opt-in AI trigger)
- Displays a clear sparkle icon + label (e.g., `Tailor CV with AI`) + subtle pill showing the current #1 active model (e.g., `gemini-2.5-flash`).
- If `ai_enabled === false`: hidden or disabled with tooltip `"Enable AI Mode in Settings to use your own API key"`.
- If `ai_enabled === true` but no keys configured: opens a clean modal linking to **Settings → BYOK API Keys**.

### `<AiLiveModelStatus />` (Shown while an AI call is in progress & on results)
- **Running state**: Animated pulse dot + `Using YOUR Gemini API · gemini-2.5-flash`
- **Failover state (toast + inline pill)**: Amber swap icon + `Gemini rate-limited → Switched to YOUR Groq API · llama-3.3-70b-versatile`
- **Completed result badge**: Subtle footer chip on every AI output (`Generated with YOUR API · groq/llama-3.3-70b-versatile`).

---

## 5. Accessibility (a11y) Standards

- WCAG AA contrast ratio (`>= 4.5:1` for body text, `>= 3:1` for large text/UI controls) in **both** Light and Dark modes.
- Full keyboard navigation (`Tab`, `Enter`, `Escape`) on Kanban cards, CV editor sections, quiz MCQ options, and modals.
- Visible focus rings (`focus-visible:ring-2 focus-visible:ring-ring`) on all interactive elements.
- Respect `prefers-reduced-motion` for all UI transitions and loading animations.
