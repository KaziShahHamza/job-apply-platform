# Commit-by-Commit & PR Execution Plan

Every change in this project follows **atomic Conventional Commits** on short-lived branches off `dev`, bundled into clear **Pull Requests**:

- **Never commit directly to `main`** (except the one-time root repo bootstrap establishing `main` & `dev` refs on GitHub).
- **PR Ownership**: The **AI agent** creates branches, makes commits, pushes, and **opens every PR** via GitHub. **Only the repository owner reviews and merges PRs.**
- **Status Legend**: `Pending` | `In Progress` | `PR Open` | `Done` — check off (`[x]`) each commit and PR as it completes.

---

## Stage 0 — Repository Bootstrap, Blueprint, Workflows & Figma PNG Designs

### Bootstrap (One-Time Base Branch Initialization)
- [x] **`0.0`** · Status: `Done` · Branch: `main` → `dev` (commit `bedf2da`)
  - Commit: `chore: initialize repository with .gitignore`
  - Action: Created initial root commit with `.gitignore` establishing `main` and `dev` locally & on `origin`. Direct commits to `main` are now permanently blocked.

### PR-01 — Platform Blueprint, CI/Security Workflows & Antigravity Plugins
- [x] **`PR-01`** · Status: `Done` (Merged into `dev` via GitHub PR #1) · `docs/platform-blueprint` → `dev` *(Agent creates PR · Owner merges)*
  - [x] **`0.1`** · `Done` · `docs: add core architecture, database, design system, feature, and plan specs`
  - [x] **`0.2`** · `Done` · `chore(git): add local hooks, GitHub CI/security workflows, and PR template`
  - [x] **`0.3`** · `Done` · `chore(agents): add git-commit, quality-security, and design-ui workspace plugins`

### PR-01b — Master `userdata.md` Spec, App Tags & Hook Hardening
- [x] **`PR-01b`** · Status: `Done` (Merged into `dev` via GitHub PR #2) · `docs/userdata-md-and-tags` → `dev` *(Agent creates PR · Owner merges)*
  - [x] **`0.3a`** · `Done` · `docs(userdata): add master userdata.md spec, web-LLM prompt generator, and app tags`
  - [x] **`0.3b`** · `Done` · `fix(agents): invoke block-main-commit hook via python3 for reliability`

### PR-01c — One-Time Blueprint Sync to `main`
- [x] **`PR-01c`** · Status: `Done` (Merged into `main` via GitHub PR #3) · `dev` → `main` *(Agent creates PR · Owner merges)*

### PR-01d — CareerCompass Branding, Next Career Step, Local Govt/Bank/MNC & Higher Studies Spec
- [ ] **`PR-01d`** · Status: `PR Open` · `docs/higher-studies-next-steps` → `dev` *(Agent creates PR · Owner merges)*
  - [x] **`0.3c`** · `Done` · `docs(pathways): add zero-AI next career step and higher studies explorer specs`
  - [x] **`0.3d`** · `Done` · `docs(brand): name the platform CareerCompass across docs and workspace agents`
  - [x] **`0.3e`** · `Done` · `docs(pathways): add zero-AI local govt, bank, enterprise, and MNC job pathways`

### PR-02 — Phase 1 Visual Designs (Figma PNGs)
- [ ] **`PR-02`** · Status: `Pending` · `docs/figma-designs` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`0.4`** · `Pending` · `docs(design): add Phase 1 Figma PNG screen mockups (light and dark)`
    - Files: `figma/design/01-*.png` … `06-*.png`, `figma/design/README.md`
    - Verify: Visual inspection of every Phase 1 screen PNG before UI coding

---

## Phase 1 — Core Application Studio, Multi-LLM Failover, Company Info & Tracker (MVP)

### PR-03 — Milestone 1.1: Monorepo, Pure Tailwind Theme Shell & FastAPI Bootstrap
- [ ] **`PR-03`** · Status: `Pending` · `chore/monorepo-bootstrap` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.1.1`** · `Pending` · `chore(web): scaffold Next.js App Router with pure Tailwind CSS, custom UI primitives, and next-themes`
    - Files: `apps/web/*`, custom Tailwind-only primitives (`apps/web/src/components/ui/*` — zero UI libraries), Light/Dark/System `ThemeProvider` + `ThemeToggle`, tokens from `docs/DESIGN_SYSTEM.md`
    - Verify: `tsc --noEmit && npm run lint && npm run build`
  - [ ] **`1.1.2`** · `Pending` · `chore(api): scaffold Python FastAPI service with Pydantic v2, ruff, mypy, and pytest`
    - Files: `apps/api/*`, `Dockerfile` (with Typst binary), `/health` endpoint
    - Verify: `ruff check . && mypy . && pytest`

### PR-04 — Milestone 1.1b: Supabase Phase 1 Schema & Auth/JWT Bridge
- [ ] **`PR-04`** · Status: `Pending` · `feat/supabase-schema-auth` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.1.3`** · `Pending` · `feat(db): add Phase 1 schema migrations with strict RLS, tags, and Vault helpers`
    - Files: `supabase/migrations/0001_phase1_core.sql` (`profiles`, `user_llm_keys`, `llm_failover_logs`, `master_cvs`, `applications`, `tailored_documents`, `companies`)
    - Verify: RLS migration guard passes for every table
  - [ ] **`1.1.4`** · `Pending` · `feat(auth): integrate Supabase Auth in Next.js and JWT dependency in FastAPI`
    - Files: `apps/web/src/middleware.ts`, auth pages (pure Tailwind + Figma PNG), `apps/api/core/auth.py`
    - Verify: `pytest tests/test_auth.py && tsc --noEmit`

### PR-05 — Milestone 1.2: Settings, Zero-AI Toggles, Multi-LLM Failover & Google Drive OAuth
- [ ] **`PR-05`** · Status: `Pending` · `feat/settings-byok-drive` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.2.1`** · `Pending` · `feat(web): build profile settings and Zero-AI Feature Control Panel`
    - Files: `apps/web/src/app/(app)/settings/*` (matching `figma/design/06-settings-*.png`)
    - Verify: Vitest + `ai_enabled=false` hides AI buttons
  - [ ] **`1.2.2`** · `Pending` · `feat(api): add Vault-backed multi-LLM priority failover router with cooldowns`
    - Files: `apps/api/services/llm_router.py`, `apps/api/routes/secrets.py` (`429`/`402`/`5xx` failover + `ai_meta`)
    - Verify: `pytest tests/test_llm_router.py` (mocked 429 failover) + `bandit`
  - [ ] **`1.2.3`** · `Pending` · `feat(web): build multi-LLM priority manager and live user-API attribution badges`
    - Files: `apps/web/src/components/ai/AiDisclaimerBanner.tsx`, `AiActionButton.tsx`, `AiLiveModelStatus.tsx`
    - Verify: Vitest + visible active model & "Your Own API" reminder
  - [ ] **`1.2.4`** · `Pending` · `feat(drive): add optional Google Drive OAuth (drive.file + spreadsheets) and folder setup`
    - Files: `apps/api/services/drive_sync.py`, `apps/api/routes/drive.py`, Settings Connect UI
    - Verify: `pytest tests/test_drive_sync.py` + narrow scope check (`drive.file` only)

### PR-06 — Milestone 1.3: Master `userdata.md` Importer & CV Builder
- [ ] **`PR-06`** · Status: `Pending` · `feat/master-cv-builder` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.3.1`** · `Pending` · `feat(schema): define canonical structured CV JSON schemas and zero-AI userdata.md round-trip parser`
    - Files: `apps/web/src/lib/schemas/cv.ts`, `apps/api/schemas/cv.py`, `apps/api/services/userdata_md_parser.py`
    - Verify: `tsc --noEmit && pytest tests/test_userdata_md_parser.py`
  - [ ] **`1.3.2`** · `Pending` · `feat(web): build userdata.md dropzone, web-LLM prompt copy card, Markdown/Form toggle editor, and CV tags`
    - Files: `apps/web/src/app/(app)/cv/*` (pure Tailwind, matching `figma/design/02-master-cv-*.png`)
    - Verify: Vitest + Light/Dark/System visual check
  - [ ] **`1.3.3`** · `Pending` · `feat(cv-import): add PDF/DOCX text extraction, Drive photo/userdata.md backup, and opt-in AI parse`
    - Files: `apps/api/services/cv_parser.py`, `apps/api/routes/cv.py`
    - Verify: `pytest tests/test_cv_parser.py` (Zero-AI + mocked AI)

### PR-07 — Milestone 1.4: JD Workspace, Instant Zero-AI Matcher & Opt-In AI Actions
- [ ] **`PR-07`** · Status: `Pending` · `feat/jd-studio` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.4.1`** · `Pending` · `feat(api): build zero-AI JD matcher (skill taxonomy, TF-IDF, experience, eligibility)`
    - Files: `apps/api/services/matcher.py`, `apps/api/data/skill_taxonomy.json`, `POST /api/match/instant`
    - Verify: `pytest tests/test_matcher.py` (`<200ms` latency check)
  - [ ] **`1.4.2`** · `Pending` · `feat(web): build JD Studio page with instant free match score and manual action bar`
    - Files: `apps/web/src/app/(app)/jd-studio/*` (pure Tailwind, matching `figma/design/03-jd-studio-*.png`)
    - Verify: Confirm 0 AI calls on JD paste
  - [ ] **`1.4.3`** · `Pending` · `feat(ai): add opt-in Deep AI Match, AI CV Tailor, and AI Cover Letter endpoints`
    - Files: `apps/api/routes/ai_studio.py` (truthful tailoring + failover + SSE active-model updates)
    - Verify: `pytest tests/test_ai_studio.py` + `zero-ai-audit`

### PR-08 — Milestone 1.5: Company Intelligence Engine
- [ ] **`PR-08`** · Status: `Pending` · `feat/company-intelligence` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.5.1`** · `Pending` · `feat(api): add zero-AI company intel pipeline (Wikidata, web meta, GitHub/ATS, 30d cache)`
    - Files: `apps/api/services/company_intel.py`, SSRF URL guard, `POST /api/company/intel`
    - Verify: `pytest tests/test_company_intel.py` + SSRF security tests
  - [ ] **`1.5.2`** · `Pending` · `feat(web): add Company Intelligence card with opt-in AI Deep Research button`
    - Files: `apps/web/src/components/jd/CompanyIntelCard.tsx`
    - Verify: Vitest + Light/Dark/System visual check

### PR-09 — Milestone 1.6: Split-Screen CV Editor, Typst PDF & DOCX Export
- [ ] **`PR-09`** · Status: `Pending` · `feat/cv-editor-export` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.6.1`** · `Pending` · `feat(api): add Typst PDF templates and python-docx exporter with strict string escaping`
    - Files: `apps/api/services/cv_renderer.py`, `apps/api/templates/typst/*.typ`
    - Verify: `pytest tests/test_cv_renderer.py` (valid PDF/DOCX + Typst injection test)
  - [ ] **`1.6.2`** · `Pending` · `feat(web): build split-screen CV editor, live preview, cover-letter templates, and export bar`
    - Files: `apps/web/src/app/(app)/editor/*` (pure Tailwind, matching `figma/design/04-cv-editor-*.png`), Drive save
    - Verify: Vitest + PDF/DOCX download without AI

### PR-10 — Milestone 1.7: Tagged Application Tracker & Google Sheets Sync
- [ ] **`PR-10`** · Status: `Pending` · `feat/application-tracker` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.7.1`** · `Pending` · `feat(web): build Table and Kanban application tracker with custom tags, filters, and CSV export`
    - Files: `apps/web/src/app/(app)/applications/*` (pure Tailwind, matching `figma/design/05-tracker-*.png`)
    - Verify: Vitest + RLS verification
  - [ ] **`1.7.2`** · `Pending` · `feat(drive): add one-click Google Sheets tracker sync endpoint and UI trigger`
    - Files: `apps/api/services/sheets_sync.py`, `POST /api/drive/sync-sheet`
    - Verify: `pytest tests/test_sheets_sync.py`

### PR-11 — Milestone 1.8: Phase 1 E2E Tests & Release `v0.1.0`
- [ ] **`PR-11a`** · Status: `Pending` · `test/phase1-e2e` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`1.8.1`** · `Pending` · `test(e2e): add Playwright Zero-AI end-to-end smoke suite and theme checks`
    - Files: `apps/web/e2e/zero-ai-flow.spec.ts`
    - Verify: Playwright passes in Light & Dark modes with `ai_enabled=false`
- [ ] **`PR-11b (Release)`** · Status: `Pending` · `release/v0.1.0` → `main` *(Agent creates PR · Owner merges · Tag `v0.1.0`)*
  - [ ] **`1.8.2`** · `Pending` · `chore(release): prepare Phase 1 release v0.1.0`
    - Verify: Full `code-reviewer`, `security-auditor`, and `qa-tester` sign-off

---

## Phase 2 — Market & Career Hub + 7-Day Job Fetcher & Alerts

### PR-12 — Market Hub, Higher Studies Pathways Schema, Seeds & Pure Tailwind UI
- [ ] **`PR-12`** · Status: `Pending` · `feat/market-hub` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`2.1`** · `Pending` · `feat(db): add Phase 2 market, company directory, role tools, 5-year outlook, higher studies, and news migrations`
  - [ ] **`2.2`** · `Pending` · `feat(web): build Market & Career Hub and zero-AI Higher Studies Pathways explorer` (matching `figma/design/07-market-hub-*.png` & `10-pathways-*.png`)

### PR-13 — 7-Day Job Fetcher, Demand Aggregator & Alerts
- [ ] **`PR-13`** · Status: `Pending` · `feat/job-fetcher-alerts` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`2.3`** · `Pending` · `feat(api): add 7-day ATS and public job API fetcher with skill/tool demand aggregator`
  - [ ] **`2.4`** · `Pending` · `feat(alerts): add tagged watched-company alerts, in-app notifications, and email digests` (matching `figma/design/08-jobs-feed-*.png`)

### PR-14 — Phase 2 Release `v0.2.0`
- [ ] **`PR-14 (Release)`** · Status: `Pending` · `release/v0.2.0` → `main` *(Agent creates PR · Owner merges · Tag `v0.2.0`)*
  - [ ] **`2.5`** · `Pending` · `test(phase2): add Phase 2 integration tests and release v0.2.0`

---

## Phase 3 — Job Preparation Hub

### PR-15 — Prep Bank, Timed Quizzes, Flashcards & Optional AI Boosters
- [ ] **`PR-15`** · Status: `Pending` · `feat/prep-hub` → `dev` *(Agent creates PR · Owner merges)*
  - [ ] **`3.1`** · `Pending` · `feat(db): add Job Prep Hub schema and seeded Tech & Digital MCQ/Q&A bank`
  - [ ] **`3.2`** · `Pending` · `feat(web): build zero-AI timed MCQ quiz runner, instant grading, and weak-topic analytics` (matching `figma/design/09-prep-hub-*.png`)
  - [ ] **`3.3`** · `Pending` · `feat(web): build tagged Interview Q&A flashcard library with bookmarks and mastery tracking`
  - [ ] **`3.4`** · `Pending` · `feat(ai): add opt-in JD-custom quiz generator and AI written-answer grader`

### PR-16 — Phase 3 Release `v0.3.0`
- [ ] **`PR-16 (Release)`** · Status: `Pending` · `release/v0.3.0` → `main` *(Agent creates PR · Owner merges · Tag `v0.3.0`)*
  - [ ] **`3.5`** · `Pending` · `test(phase3): add Phase 3 E2E tests and release v0.3.0`
