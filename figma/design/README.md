# Figma PNG Screen Designs (`figma/design/`)

Place exported **Figma PNG images** for each screen in this folder **before** we begin implementing the corresponding UI pages in `apps/web`.

The `design-ui-kit` plugin (`figma-to-ui` skill & `ui-builder` subagent) will visually inspect every PNG here and build the exact matching layouts using **pure Tailwind CSS** (zero external UI component libraries) with **Light, Dark, and System** theme support.

---

## Recommended File Naming Convention

Use numbered screen prefixes with `-light.png` and `-dark.png` suffixes (optional `*-mobile.png` for custom mobile layouts):

### Phase 1 Screens (Core MVP)
- [ ] `01-dashboard-light.png` / `01-dashboard-dark.png` — Main dashboard overview
- [ ] `02-master-cv-light.png` / `02-master-cv-dark.png` — Master CV structured form builder & import
- [ ] `03-jd-studio-light.png` / `03-jd-studio-dark.png` — JD paste, instant zero-AI match score, Company Info card & manual action bar
- [ ] `04-cv-editor-light.png` / `04-cv-editor-dark.png` — Split-screen CV editor + live LaTeX-style preview + export bar
- [ ] `05-tracker-light.png` / `05-tracker-dark.png` — Application Tracker (Table & Kanban views + Sheets sync)
- [ ] `06-settings-light.png` / `06-settings-dark.png` — Feature & AI Control Panel, Multi-LLM Failover priority list, Theme & Google Drive connection

### Phase 2 Screens (Market Hub, Higher Studies Pathways & 7-Day Jobs)
- [ ] `07-market-hub-light.png` / `07-market-hub-dark.png` — Local/Remote top companies, platforms, role tools/skills, 5-year outlook & 30-day news
- [ ] `08-jobs-feed-light.png` / `08-jobs-feed-dark.png` — 7-day matched job postings & watched company alerts
- [ ] `10-pathways-light.png` / `10-pathways-dark.png` — Next career steps, Local Govt/Bank/Enterprise/MNC job pathways (where/when/how to apply) & Local/Abroad Masters/PhD explorer (strictly zero-AI, with info disclaimer banner, trend badges, approx costs & sample universities)

### Phase 3 Screens (Job Prep Hub)
- [ ] `09-prep-hub-light.png` / `09-prep-hub-dark.png` — Timed MCQ quiz runner, Interview Q&A flashcards & weak-topic analytics

---

## Tips for Exporting PNGs from Figma
1. Export top-level desktop frames at **1x or 2x PNG** (`1440px` base width) so typography, borders, badges, and spacing are crystal clear when inspected.
2. Include both **Light** and **Dark** theme variants where helpful so semantic Tailwind tokens match your exact palette.
3. Show the **Active Model + "Your Own API Key" badge** in JD Studio / CV Editor screens so its placement and styling are matched faithfully.
