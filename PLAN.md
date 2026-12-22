# Implementation Plan — CareerCompass

This roadmap breaks development into **3 focused phases**, prioritizing a rock-solid **Zero-AI-First** core in Phase 1 before layering market intelligence, automated job fetching, and interview preparation.

For the exact atomic branch, commit, and PR sequence, see [`docs/COMMIT_PLAN.md`](./docs/COMMIT_PLAN.md).

---

## Pre-Code Gate: Visual Design & Branch Hygiene

Before writing Phase 1 application code:
1. **Gitflow-Lite Ready**: Work exclusively on feature branches off `dev` (never commit directly to `main`). Activate `.githooks/` locally. The agent opens PRs; the repository owner reviews and merges every PR.
2. **Figma PNG Visualization**: Save initial Figma PNG mockups (Light & Dark variants) in [`figma/design/`](./figma/design/README.md) so every screen layout, spacing, and visual hierarchy is reviewed before UI implementation.

---

## Phase 1: Core Application Studio, Multi-LLM Failover, Company Info & Tracker (MVP)

**Goal**: A user can sign up, switch Dark/Light/System themes, import their career data via the recommended **`userdata.md`** master Markdown file (with built-in copyable prompts for ChatGPT/Gemini/Claude) or PDF/DOCX/manual form, configure 1+ BYOK LLM keys with priority failover, paste any JD for an instant zero-AI match score, inspect company intelligence, optionally tailor their CV & cover letter, export ATS-friendly PDF & DOCX to their own Google Drive, and track tagged applications with Google Sheets sync.

### Milestones

1. **1.1 Monorepo, Theme Shell & Infrastructure Bootstrap**
   - Initialize `apps/web` (Next.js App Router, TypeScript, **Pure Tailwind CSS** with custom accessible in-house primitives — zero third-party UI libraries — and `next-themes` supporting **Light / Dark / System** modes with zero FOUC) and `apps/api` (Python 3.12+, FastAPI, `uv`, Pydantic v2, Typst binary in Dockerfile).
   - Set up Supabase migrations, RLS policies, tag columns/indexes, and Vault helper functions.
   - Implement shared Supabase JWT verification middleware in FastAPI.
   - Review Phase 1 PNG mockups in `figma/design/` and map design tokens into `apps/web/src/app/globals.css`.

2. **1.2 Auth, Profile, Settings, Feature Control Panel & Multi-LLM Failover**
   - Supabase Auth UI: Email/Password + Google Sign-In.
   - Profile setup: country/city/timezone, primary field/track, target roles, work authorization & remote preferences.
   - **Feature & AI Control Panel** in Settings: Global **`AI Features: ON / OFF`** toggle + granular per-feature toggles.
   - **Multi-LLM Priority Chain Manager (BYOK)**: Add multiple provider keys (Gemini, OpenAI, Anthropic, Groq, OpenRouter), drag-and-drop priority ranking (`#1 → #2 → #3`), enable/disable per key, `[Test Connection]`, and live cooldown status.
   - FastAPI `services/llm_router.py`: iterates keys by `priority_order`, skips keys in cooldown, fails over on `429` / `402` / `5xx`, and returns `ai_meta` (`provider`, `model`, `key_label`, `is_user_api: true`, `failover_events[]`).
   - **Global User-API Attribution & Active-Model Indicator**: Reusable `<AiDisclaimerBanner />`, `<AiActionButton />`, and `<AiLiveModelStatus />`.
   - **Optional 1-Click Google Drive Connection**: OAuth flow requesting `drive.file` + `spreadsheets`, creating `CareerCompass/` folder in the user's Drive and saving encrypted refresh token.

3. **1.3 Master `userdata.md` Importer & CV Builder (Zero-AI + Optional AI Import)**
   - **Recommended `userdata.md` Master File Flow** (see [`docs/USERDATA_MD_SPEC.md`](./docs/USERDATA_MD_SPEC.md)):
     - Built-in **`[Copy Prompt for ChatGPT / Gemini / Claude]`** card + **`[Download userdata.template.md]`** so users can generate their structured `userdata.md` for free using any web LLM.
     - Drag-and-drop `userdata.md` upload / paste → deterministic zero-AI Python parser (`POST /api/cv/import-md`) populates `profiles` + `master_cvs.cv_json` in `<50ms` and backs up `userdata.md` to Google Drive.
     - Toggleable **Markdown View ↔ Structured Form Editor** + 1-click `[Download userdata.md]` round-trip export + custom CV tags (e.g., `backend`, `fullstack`, `remote`).
   - **Alternative Inputs**: Full manual CRUD form editor with reorderable bullets, profile photo upload to Google Drive, and PDF/DOCX upload (zero-AI text extraction + optional `[Parse Uploaded CV with AI]` button).

4. **1.4 JD Paste Workspace & Instant Zero-AI Match Score**
   - Clean workspace where user pastes JD text (plus optional job URL, company name, role title).
   - **Instant Zero-AI Matcher (`POST /api/match/instant`)**: Skill taxonomy extractor + TF-IDF keyword overlap + years-of-experience regex + location/remote eligibility check in `< 200ms`.
   - **Manual Action Bar** (all click-triggered, never auto-run): `[Fetch Company Info]`, `[Deep AI Match Breakdown]`, `[Duplicate Master CV & Edit Manually]` / `[Tailor CV with AI]`, `[Write Cover Letter from Template]` / `[Generate Cover Letter & Email with AI]`, `[Save to Application Tracker]`.

5. **1.5 Company Intelligence Engine (`POST /api/company/intel`)**
   - Shared 30-day Postgres `companies` cache + Wikidata/Wikipedia API + polite public website metadata scrape + tech-stack inference from JD, GitHub org, and ATS postings + optional `[AI Deep Research]` button.

6. **1.6 Split-Screen CV Editor, Typst PDF & DOCX Export + Drive Save**
   - Split-screen UI aligned with `figma/design/` PNG designs: structured editor on left, live white printable ATS-friendly LaTeX-style preview on right, template switcher (`Classic LaTeX`, `Modern Clean`, `Compact Tech`).
   - Cover letter & application email editor with free variable-filled templates (zero-AI) or BYOK AI generation.
   - Python export endpoints: `POST /api/export/pdf` (**Typst**) and `POST /api/export/docx` (**`python-docx`**) + direct download + 1-click `[Save to Google Drive]`.

7. **1.7 Tagged Application Tracker & Google Sheets Sync**
   - Interactive **Table View** + **Kanban Board** (`Saved`, `Applied`, `Interview`, `Offer`, `Rejected`) with **custom tags** (`remote`, `priority`, `referral`, `dream-company`, `follow-up`, etc.) and tag filters.
   - CSV export + 1-click `[Sync to Google Sheet]` in user's Drive.

8. **1.8 Phase 1 Code Review, Security Audit & E2E Testing**
   - Full `pytest` + `vitest` + Playwright Zero-AI E2E smoke test + Dark/Light/System visual pass.
   - Run `security-auditor` and `code-reviewer` subagents; merge `release/v0.1.0` → `main` via PR and tag `v0.1.0`.

---

## Phase 2: Market & Career Hub, Higher Studies Pathways + 7-Day Job Fetcher & Company Alerts

1. **2.1 Market & Career Hub**: Local & Remote Top Companies (BD/IN/PK + Global Remote), Local & Remote Job Platforms (with country/visa/remote eligibility tags), In-Demand Roles + Current Tools & Skills (30-day frequency counts), **5-Year Field Outlook**, and **Last-30-Days Field News Feed**.
2. **2.2 Next Career Step, Local Govt/Bank/MNC & Higher Studies Explorer (`/pathways` — Strictly Zero-AI Functional Only)**:
   - Deterministic, non-AI post-graduation roadmap filtered by the user's country, field, skills, and certifications.
   - **Local Govt, Bank, Local Enterprise & MNC Pathways**: Aligned lists of government positions/cadres/sections, public & private bank roles, and local enterprise/MNC graduate tracks — detailing **where, when, and how to apply** with official recruitment portal links.
   - **Local & Abroad Higher Studies (Masters & PhD)**: Curated countries showing international-student trend indicators (`Becoming Easier`, `Welcoming`, `Competitive`, `Tightening`), approximate tuition & monthly living cost ranges, common scholarships (DAAD, Erasmus Mundus, MEXT, Fulbright, etc.), and sample universities with official URLs.
   - Always displays a prominent **"Informational Guide Only — not 100% accurate; please research & verify circulars, dates, and rules manually on official portals"** disclaimer banner.
3. **2.3 7-Day Job Fetcher & Favorite Company Monitor**: Scheduled polling of Greenhouse/Lever/Ashby/Workable + free job APIs/RSS (last 7 days), automatic skill/tool/region tagging, and custom tags on watched companies.
4. **2.4 Matching Alerts & Notification Digests**: Zero-AI matching (optional BYOK scoring toggle) + in-app bell + Resend/AWS SES daily digests + 1-click `[Open in JD Studio]`.

---

## Phase 3: Job Preparation Hub (Quizzes, MCQs, Q&A & Analytics)

1. **3.1 Curated Question & Q&A Bank** (seeded Postgres bank across Tech & Digital fields, Junior/Mid/Senior).
2. **3.2 Timed Quizzes, Practice Tests & Analytics (Zero-AI)** (instant grading, explanations, score history, weak-skill breakdown).
3. **3.3 Interview Q&A Flashcards, Bookmarks & Custom Tags** (technical + behavioral flashcards with custom study tags and mastery state).
4. **3.4 Optional BYOK Prep Boosters** (`[Generate Custom Quiz from Pasted JD]` and `[AI-Grade My Written Answer]`, using multi-LLM failover + visible model badge).
