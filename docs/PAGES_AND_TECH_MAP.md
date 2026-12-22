# Master Map — Pages, Features & Technology Stack

This document is the single-source-of-truth blueprint mapping every page, its Zero-AI and Opt-In AI features, matching Figma PNG design file, and the exact technologies used across the stack.

---

## 1. Exact Technology Stack (Lean & Zero-Bloat)

| Layer | Technology / Library | Purpose | Strictly Excluded |
| :--- | :--- | :--- | :--- |
| **Frontend Framework** | **Next.js (App Router)** + **React 19** + **TypeScript (`strict`)** | SSR/RSC pages, routing, interactive workspaces | — |
| **Styling & UI** | **Pure Tailwind CSS** + **`next-themes`** (`Light` / `Dark` / `System`) | 100% custom in-house accessible components in `apps/web/src/components/ui/` | **NO UI libraries** (no shadcn/ui, Radix, MUI, Chakra, AntD, Mantine, DaisyUI, Headless UI) |
| **Icons** | Lightweight inline SVGs or `lucide-react` | Crisp scalable icons matching Figma PNGs | Heavy icon packs |
| **Frontend Validation** | **Zod** | Canonical TypeScript schemas matching FastAPI Pydantic models | `any` types |
| **Frontend Testing** | **Vitest** + **Playwright** | Unit tests + Zero-AI E2E smoke tests + Light/Dark checks | — |
| **Backend Framework** | **Python 3.12+** + **FastAPI** + **Pydantic v2** + **Uvicorn** | Async REST/SSE API, JWT verification, services | Heavy monolith ORMs |
| **Master Profile Parser** | **Python (`pyyaml` + Markdown section parser)** | `<50ms` deterministic Zero-AI round-trip parser for `userdata.md` ↔ `cv_json` | Requiring AI to import user profile |
| **Zero-AI Matcher** | **Python (`scikit-learn` TF-IDF / `rapidfuzz` / regex + curated skill taxonomy JSON)** | `<200ms` deterministic JD match score, skill/tool extraction, eligibility check | Forced LLM calls on paste |
| **Document Engine** | **`pymupdf` (PyMuPDF)**, **`python-docx`**, **Typst CLI** (~30MB binary) | Parse uploaded PDF/DOCX; compile LaTeX-grade PDFs & ATS-safe DOCX | Heavy 2GB TeX Live |
| **Multi-LLM BYOK** | **LiteLLM** (`services/llm_router.py`) | Priority failover (`429`/`402`/`5xx` → cooldown → next key) across Gemini, OpenAI, Anthropic, Groq, OpenRouter | Platform-billed AI / silent calls |
| **External Fetchers** | **`httpx` (Async)** + **`beautifulsoup4`** + **`feedparser`** + SSRF IP validator | Wikidata/Wikipedia, public website meta, GitHub org, ATS APIs (Greenhouse/Lever/Ashby/Workable), RSS/HN news | Unprotected scraping / LinkedIn ToS scraping |
| **Database, Auth & Vault** | **Supabase** (**PostgreSQL + RLS + Auth + Vault + `pg_cron`**) | User data, custom tags, shared caches, encrypted BYOK keys & Drive tokens | Plaintext API keys |
| **Personal File Storage** | **Google Drive API (`drive.file`)** + **Google Sheets API (`spreadsheets`)** | User's `userdata.md` backup, uploaded CVs, profile photos, generated PDF/DOCX, synced tracker Sheet | Full `drive` scope / permanent server disk storage |
| **Email Alerts** | **Resend / Brevo** (Stage 1) → **AWS SES** (Scale) | Daily/instant job & watched-company email digests | — |
| **Backend Quality** | **`pytest`**, **`ruff`**, **`mypy`**, **`bandit`**, **`pip-audit`** | Lint, strict typing, unit/API tests, SAST | — |

---

## 2. Page-by-Page Feature & Tech Architecture

### Public & Auth Routes (Phase 1)

| Route | Figma PNG | Key Features | Tech & Backend Endpoints |
| :--- | :--- | :--- | :--- |
| **`/`** (Landing) | `00-landing-*.png` *(optional)* | Zero-AI-First + `userdata.md` + Own Drive + BYOK value prop, Light/Dark/System preview, Sign In / Get Started CTA | Next.js RSC + pure Tailwind CSS |
| **`/login`**, **`/signup`**, **`/auth/callback`** | `00-auth-*.png` *(optional)* | Email/Password + Google Sign-In via Supabase Auth, session middleware redirect | Supabase Auth (`@supabase/ssr`) |

---

### Core App Pages — Phase 1 (MVP)

| Page & Route | Figma PNG | Zero-AI Core Features (Works With 0 API Keys) | Opt-In BYOK AI Features (Explicit Buttons Only) | Data & API Endpoints |
| :--- | :--- | :--- | :--- | :--- |
| **Dashboard** `/dashboard` | `01-dashboard-light.png` `01-dashboard-dark.png` | Quick-paste JD box, `userdata.md` completeness nudge, Application status summary counts, recent 7-day job alerts *(P2)*, weak prep topics *(P3)*, latest 30-day news preview *(P2)* | None (strictly zero AI on page load) | Direct Supabase RLS queries (`applications`, `notifications`, `quiz_attempts`, `field_news_items`) |
| **Master CV & `userdata.md`** `/cv` | `02-master-cv-light.png` `02-master-cv-dark.png` | **Recommended**: Drag-and-drop / paste **`userdata.md`** (instant `<50ms` zero-AI import + Google Drive backup), **`[Copy Prompt for ChatGPT / Gemini / Claude]`** + `[Download userdata.template.md]`, Markdown ↔ Structured Form toggle editor, `[Download userdata.md]`, custom CV **tags**, profile photo upload to Drive, PDF/DOCX text extraction fallback | `[Parse Uploaded PDF/DOCX with AI]` (optional fallback for raw PDF/DOCX uploads) | Supabase RLS (`master_cvs`, `profiles`); FastAPI `POST /api/cv/import-md`, `GET /api/cv/export-md`, `POST /api/cv/extract`, `POST /api/cv/parse-ai`, `POST /api/drive/upload-photo` |
| **JD Studio** `/jd-studio` | `03-jd-studio-light.png` `03-jd-studio-dark.png` | Paste JD → **Instant Free Match Score (<200ms)** (0–100 score, matched/missing skills, experience & location/remote eligibility flags); **`[Fetch Company Info]`** button (founded year, size, HQ, description, tech stack from 30-day cached Wikidata/web/GitHub); `[Duplicate Master CV & Edit Manually]`; `[Use Free Cover Letter Template]`; `[Save to Tracker]` with custom tags | `[Deep AI Match Breakdown]`, `[Tailor CV with AI]`, `[Write Custom Cover Letter & Email]`, `[AI Deep Research]` inside Company Card — all displaying `<AiLiveModelStatus />` (exact model + "Your Own API Key") | FastAPI `POST /api/match/instant`, `POST /api/company/intel`, `POST /api/ai/deep-match`, `POST /api/ai/tailor-cv`, `POST /api/ai/cover-letter`, `POST /api/ai/company-research` |
| **Split-Screen CV & Cover Letter Editor** `/editor/[docId]` | `04-cv-editor-light.png` `04-cv-editor-dark.png` | Left pane: section/bullet editor + JD keyword coverage checklist + Cover Letter / Email template tabs. Right pane: live LaTeX-style printable paper preview (stays white even in Dark Mode) + template switcher (`Classic LaTeX`, `Modern Clean`, `Compact Tech`). Export: `[Download PDF]` (Typst), `[Download DOCX]` (`python-docx`), `[Save to Google Drive]` | `[Rewrite Selected Section with AI]` (optional button, truthful only, shows active model badge) | Supabase RLS (`tailored_documents`); FastAPI `POST /api/export/pdf`, `POST /api/export/docx`, `POST /api/drive/save-export` |
| **Application Tracker** `/applications` | `05-tracker-light.png` `05-tracker-dark.png` | Interactive **Table View** + **Kanban Board** (`Saved`, `Applied`, `Interview`, `Offer`, `Rejected`), custom **tags** (`priority`, `remote`, `referral`, `dream-company`), tag filters & search, links to tailored CV/cover letter & Drive files, follow-up date reminders, `[Export CSV]`, `[Sync to Google Sheet]` | None | Supabase RLS (`applications`); FastAPI `POST /api/drive/sync-sheet` |
| **Settings & Control Panel** `/settings` | `06-settings-light.png` `06-settings-dark.png` | Profile (country, city, field, target roles, work eligibility); **Appearance (`Light` / `Dark` / `System`)**; **Feature & AI Control Panel** (Master AI `ON/OFF` + per-feature toggles); **1-Click Google Drive Connect** (`drive.file` + `spreadsheets`); Alert frequency (`Off` / `Instant` / `Daily`) | **Multi-LLM Priority Chain Manager**: add multiple BYOK keys (Gemini, OpenAI, Anthropic, Groq, OpenRouter), drag-and-drop failover priority (`#1 → #2 → #3`), `[Test Connection]`, cooldown status & failover logs + `<AiDisclaimerBanner />` | Supabase RLS (`profiles`, `user_llm_keys`, `llm_failover_logs`); FastAPI `POST/DELETE/PATCH /api/secrets/llm-keys`, `POST /api/secrets/test-key`, `GET /api/drive/oauth/start` |

---

### Market Intelligence & Jobs — Phase 2

| Page & Route | Figma PNG | Zero-AI Core Features | Opt-In BYOK AI Features | Data & API Endpoints |
| :--- | :--- | :--- | :--- | :--- |
| **Market & Career Hub** `/market` | `07-market-hub-light.png` `07-market-hub-dark.png` | **1. Local & Remote Top Companies** (BD/IN/PK + Global Remote, tech stack, `[Watch Company]`)<br>**2. Local & Remote Job Platforms** (eligibility & visa/timezone tags)<br>**3. In-Demand Roles, Current Tools & Skills** (role picker, real 30-day job-post demand counts, gap vs user's CV)<br>**4. 5-Year Field Outlook** (growing specializations, emerging tools, AI impact, trajectory)<br>**5. Last-30-Days Field News** (RSS/HN/GitHub Trending filtered by field/stack) | `[Generate My Personal 5-Year Career & Skill Plan]`, `[Summarize This Month's News for My Stack]` | Supabase read-only tables (`top_companies_directory`, `regional_platforms`, `role_tools_skills`, `field_outlooks`, `field_news_items`); Python scheduled workers |
| **Jobs Feed & Alerts** `/jobs` | `08-jobs-feed-light.png` `08-jobs-feed-dark.png` | Rolling **last-7-days** skill-matched job postings (ATS boards + free public job APIs), country/remote eligibility filter, tagged **Watched Companies Manager** (Greenhouse, Lever, Ashby, Workable), in-app notification bell + email digest, 1-click `[Prepare Application]` → opens in JD Studio | Optional Settings toggle: `AI Background Job Scoring` + optional BYOK web-search for custom non-ATS career pages | Supabase (`job_postings`, `watched_companies`, `notifications`); Python scheduled fetcher + Resend/SES digest worker |
| **Career Pathways & Higher Studies** `/pathways` | `10-pathways-light.png` `10-pathways-dark.png` | **Strictly Functional / Zero-AI Only**: Post-graduation next career steps matched deterministically to user's country/field/skills/certs; **Local Govt, Bank, Local Enterprise & MNC Pathways** (aligned positions/cadres/roles + where, when, and how to apply + official portal links); Local & Abroad **Masters & PhD** country explorer with international-student trend badges, approx tuition & living cost ranges, common scholarships, sample universities; and a **permanent "Informational Guide Only — verify manually" disclaimer banner** | **None (Strictly Zero-AI Only)** | Supabase read-only curated tables (`career_next_steps`, `local_sector_pathways`, `study_abroad_countries`, `study_universities`) |

---

### Interview & Job Preparation — Phase 3

| Page & Route | Figma PNG | Zero-AI Core Features | Opt-In BYOK AI Features | Data & API Endpoints |
| :--- | :--- | :--- | :--- | :--- |
| **Job Prep Hub** `/prep` | `09-prep-hub-light.png` `09-prep-hub-dark.png` | **Timed MCQ Tests & Practice Quizzes** (filter by field/skill/difficulty, instant zero-AI grading, per-question explanations); **Tagged Interview Q&A Flashcards** (technical & behavioral model answers, custom tags, bookmarks, mastery status); **Results & Weak-Topic Analytics** (score trend, per-skill accuracy, `[Practice Weak Topics]`) | `[Generate Custom Quiz from a Saved JD]`, `[AI-Grade My Written Answer]` (structured rubric feedback with active-model badge) | Supabase (`prep_questions`, `quiz_attempts`, `quiz_answers`, `user_qa_bookmarks`); FastAPI `POST /api/ai/prep/jd-quiz`, `POST /api/ai/prep/grade-answer` |
