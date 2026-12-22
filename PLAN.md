# Implementation Plan — Job Apply Platform

This roadmap breaks development into **3 focused phases**, prioritizing a rock-solid **Zero-AI-First** core in Phase 1 before layering market intelligence, automated job fetching, and interview preparation.

For the exact atomic branch-and-commit sequence, see [`docs/COMMIT_PLAN.md`](./docs/COMMIT_PLAN.md).

---

## Pre-Code Gate: Visual Design & Branch Hygiene

Before writing Phase 1 application code:
1. **Gitflow-Lite Ready**: Work exclusively on feature branches off `dev` (never commit directly to `main`). Activate `.githooks/` locally. The agent opens PRs; the repository owner reviews and merges every PR.
2. **Figma PNG Visualization**: Save initial Figma PNG mockups (Light & Dark variants) in [`figma/design/`](./figma/design/README.md) so every screen layout, spacing, and visual hierarchy is reviewed before UI implementation.

---

## Phase 1: Core Application Studio, Multi-LLM Failover, Company Info & Tracker (MVP)

**Goal**: A user can sign up, switch Dark/Light/System themes, build/import their Master CV, configure 1+ BYOK LLM keys with priority failover, paste any JD for an instant zero-AI match score, inspect company intelligence, optionally tailor their CV & cover letter (manually or via their own API key with active-model attribution), export ATS-friendly PDF & DOCX to their own Google Drive, and track applications with Google Sheets sync.

### Milestones

1. **1.1 Monorepo, Theme Shell & Infrastructure Bootstrap**
   - Initialize `apps/web` (Next.js App Router, TypeScript, **Pure Tailwind CSS** with custom accessible in-house primitives — zero third-party UI libraries — and `next-themes` supporting **Light / Dark / System** modes with zero FOUC) and `apps/api` (Python 3.12+, FastAPI, `uv`, Pydantic v2, Typst binary in Dockerfile).
   - Set up Supabase migrations, RLS policies, and Vault helper functions.
   - Implement shared Supabase JWT verification middleware in FastAPI.
   - Review Phase 1 PNG mockups in `figma/design/` and map design tokens into `apps/web/src/app/globals.css`.

2. **1.2 Auth, Profile, Settings, Feature Control Panel & Multi-LLM Failover**
   - Supabase Auth UI: Email/Password + Google Sign-In.
   - Profile setup: country/city/timezone, primary field/track, target roles, work authorization & remote preferences.
   - **Feature & AI Control Panel** in Settings:
     - Global **`AI Features: ON / OFF`** toggle + granular per-feature toggles.
   - **Multi-LLM Priority Chain Manager (BYOK)**:
     - Add multiple provider keys (Gemini, OpenAI, Anthropic, Groq, OpenRouter), drag-and-drop priority ranking (`#1 → #2 → #3`), enable/disable per key, `[Test Connection]`, and live cooldown status indicator.
     - FastAPI `services/llm_router.py`: iterates keys by `priority_order`, skips keys in cooldown, automatically fails over on `429` / `402` / `5xx`, records cooldown window, and returns `ai_meta` (`provider`, `model`, `key_label`, `is_user_api: true`, `failover_events[]`).
   - **Global User-API Attribution & Active-Model Indicator**:
     - Reusable `<AiStatusBanner />` and `<AiRunBadge />` showing `"Using YOUR API key (not this app's AI) · <Provider> / <Model>"` while running and on results, plus failover toast when switching keys.
   - **Optional 1-Click Google Drive Connection**: OAuth flow requesting `drive.file` + `spreadsheets`, creating `JobApplyPlatform/` folder in the user's Drive and saving encrypted refresh token.

3. **1.3 Master CV Builder (Zero-AI + Optional AI Import)**
   - Canonical structured CV JSON schema (personal info, summary, experience, projects, education, skills, certifications, links).
   - Full manual CRUD form editor for all sections + reorderable bullets.
   - Profile photo upload → saved directly to user's Google Drive (`drive.file`).
   - CV file upload (PDF/DOCX): zero-AI text extraction + optional `[Parse Uploaded CV with AI]` button.

4. **1.4 JD Paste Workspace & Instant Zero-AI Match Score**
   - Clean workspace where user pastes JD text (plus optional job URL, company name, role title).
   - **Instant Zero-AI Matcher (`POST /api/match/instant`)**:
     - Deterministic Python skill taxonomy extractor + TF-IDF keyword overlap + years-of-experience regex check + location/remote eligibility check in `< 200ms`.
   - **Manual Action Bar** (all click-triggered, never auto-run):
     - `[Fetch Company Info]`
     - `[Deep AI Match Breakdown]` *(BYOK)*
     - `[Duplicate Master CV & Edit Manually]` *(Zero-AI)* / `[Tailor CV with AI]` *(BYOK)*
     - `[Write Cover Letter from Template]` *(Zero-AI)* / `[Generate Cover Letter & Email with AI]` *(BYOK)*
     - `[Save to Application Tracker]` *(Zero-AI)*

5. **1.5 Company Intelligence Engine (`POST /api/company/intel`)**
   - Shared 30-day Postgres `companies` cache so repeated lookups are instant and free.
   - Zero-AI enrichment pipeline: Wikidata/Wikipedia API + polite public website metadata scrape + tech-stack inference from JD, public GitHub org, and public ATS postings.
   - Optional `[AI Deep Research]` button (BYOK, with active-model badge) for lesser-known startups.

6. **1.6 Split-Screen CV Editor, Typst PDF & DOCX Export + Drive Save**
   - Split-screen UI aligned with `figma/design/` PNG designs: structured section/bullet editor on the left, live ATS-friendly LaTeX-style preview on the right, template switcher (`Classic LaTeX`, `Modern Clean`, `Compact Tech`).
   - Cover letter & application email editor with free variable-filled templates (zero-AI) or BYOK AI generation.
   - Python export endpoints: `POST /api/export/pdf` (**Typst**) and `POST /api/export/docx` (**`python-docx`**) + direct download + 1-click `[Save to Google Drive]`.

7. **1.7 Application Tracker & Google Sheets Sync**
   - Interactive **Table View** + **Kanban Board** (`Saved`, `Applied`, `Interview`, `Offer`, `Rejected`) in Postgres.
   - CSV export + 1-click `[Sync to Google Sheet]` in user's Drive.

8. **1.8 Phase 1 Code Review, Security Audit & E2E Testing**
   - Full `pytest` + `vitest` + Playwright Zero-AI E2E smoke test + Dark/Light/System visual pass.
   - Run `security-auditor` and `code-reviewer` subagents; merge `dev` → `main` via release PR.

---

## Phase 2: Market & Career Hub + 7-Day Job Fetcher & Company Alerts

**Goal**: Give users a grounded, region-aware Market & Career Hub (local & remote top companies, platforms, in-demand roles/tools/skills, 5-year field outlook, and last-30-days field news) plus automated 7-day job discovery and favorite company alerts.

### Milestones

1. **2.1 Market & Career Hub (Curated + Live Data)**
   - Deep initial curation for **Tech & Digital fields** across **Bangladesh, India, Pakistan, and Global Remote** (generic schema extensible globally).
   - **Local & Remote Top Companies Directory** with `[Watch Company]` button.
   - **Local & Remote Job Platforms Directory** with country/timezone/visa-eligibility badges.
   - **In-Demand Roles, Current Tools & Skills** backed by rolling 30-day job-posting frequency counts.
   - **5-Year Field Outlook** per field + optional BYOK `[Generate My Personal 5-Year Career Plan]`.
   - **Last-30-Days Field News Feed** (RSS, Hacker News, GitHub Trending) + optional BYOK summary button.

2. **2.2 7-Day Job Fetcher & Favorite Company Monitor**
   - Scheduled Python worker polling public ATS JSON boards (**Greenhouse, Lever, Ashby, Workable**) + free job APIs/RSS (Remotive, Arbeitnow, RemoteOK, Jobicy, Adzuna, HN) filtered strictly to the **last 7 days**.
   - Normalization, deduplication, and automatic skill/tool/region-eligibility extraction.
   - Optional BYOK search/grounding connector for custom non-ATS career pages.

3. **2.3 Matching Alerts & Notification Digests**
   - Zero-AI skill + eligibility matching (optional BYOK AI scoring toggle using failover chain) + in-app bell + **Resend** email digests + 1-click `[Open in JD Studio]`.

---

## Phase 3: Job Preparation Hub (Quizzes, MCQs, Q&A & Analytics)

**Goal**: Provide a complete, zero-AI-first interview & job preparation suite with timed MCQ tests, curated Q&A flashcards, score tracking, and optional BYOK JD-tailored practice.

### Milestones

1. **3.1 Curated Question & Q&A Bank** (seeded Postgres bank across Tech & Digital fields, Junior/Mid/Senior).
2. **3.2 Timed Quizzes, Practice Tests & Analytics (Zero-AI)** (instant grading, explanations, score history, weak-skill breakdown).
3. **3.3 Interview Q&A Flashcards & Bookmarks** (technical + behavioral flashcards with mastery state).
4. **3.4 Optional BYOK Prep Boosters** (`[Generate Custom Quiz from Pasted JD]` and `[AI-Grade My Written Answer]`, using multi-LLM failover + visible model badge).
