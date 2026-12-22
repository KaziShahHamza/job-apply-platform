# AGENTS.md — Contributor & AI Agent Guidelines

This document defines the architectural invariants, coding standards, git discipline, and strict guardrails for humans and AI agents building the **Job Apply Platform**.

---

## 1. Non-Negotiable Product & Architectural Invariants

Every feature, commit, PR, and migration **must** respect these 9 rules:

1. **Zero-AI-First Rule**
   - Every core user flow must work **without** an LLM API key configured.
   - Never make an LLM call a hard prerequisite for viewing a page, editing a CV, exporting PDF/DOCX, scoring a pasted JD, viewing company info, tracking applications, browsing market intelligence, or taking prep quizzes.
   - Always provide a deterministic/template/curated path alongside any opt-in AI path.
2. **Explicit User Trigger Rule (No Silent AI Calls)**
   - Never auto-trigger LLM API calls on page load, on text paste, or on form blur.
   - Pasting a JD triggers **only** the fast, zero-AI Python matching endpoint (`< 200ms`).
   - All BYOK AI operations (Tailor CV, Write Cover Letter, Deep AI Match, AI Company Deep Research, Generate JD Quiz, AI Grade Answer) must be gated behind explicit user-clicked buttons and respect the user's `feature_toggles` in `profiles`.
3. **Multi-LLM Failover & User-API Attribution Rule**
   - Users can configure multiple BYOK LLM keys ordered by `priority_order`.
   - When an active key returns rate-limit (`429`), quota/billing (`402`), or transient upstream errors (`500`/`502`/`503`/`529`), `services/llm_router.py` must place that key into cooldown and automatically retry the next enabled key in priority order.
   - Every AI response payload must include `ai_meta` (`provider`, `model`, `key_label`, `is_user_api: true`, `failover_events[]`).
   - Every AI loading state, result panel, and failover toast in the UI must visibly show:
     - That the work is powered by **the user's own API key (not the platform's AI)**, and
     - The **exact active provider & model name** currently running or used.
4. **Personal File Privacy Rule ("Own Drive")**
   - User-uploaded CVs, profile photos, and generated PDF/DOCX exports must be stored in the user's own Google Drive using the narrow `drive.file` scope (plus `spreadsheets` for optional tracker sync).
   - Never request broad `https://www.googleapis.com/auth/drive` (full Drive read/write) scope.
   - Never persist raw uploaded user files or photos permanently on the Python API filesystem; process in memory or ephemeral `/tmp` and clean up immediately.
5. **BYOK Secret Security Rule**
   - User LLM API keys and Google OAuth refresh tokens must be encrypted via **Supabase Vault** (or server-side envelope encryption backed by a secret key outside Postgres).
   - Never return decrypted API keys or refresh tokens to the Next.js frontend or log them in FastAPI logs/error traces.
   - All LLM requests must go through **LiteLLM** in `apps/api/services/llm_router.py`.
6. **Database Security (RLS Everywhere)**
   - Every user-owned table in Supabase Postgres must have `ROW LEVEL SECURITY` enabled with strict `auth.uid() = user_id` policies.
   - Shared read-only/cached tables (`companies`, `regional_platforms`, `top_companies_directory`, `role_tools_skills`, `field_outlooks`, `field_news_items`, `job_postings`, `prep_questions`) allow authenticated `SELECT`, while writes are restricted strictly to the Python backend (`service_role`).
7. **Honest AI CV Tailoring Rule**
   - AI CV tailoring prompts must **never fabricate** work experience, degrees, metrics, or skills not present in the user's Master CV JSON. Tailoring may only reorder, reframe, and emphasize existing truthful experience to align with the JD.
8. **Gitflow-Lite, Never Commit to `main` & PR Ownership Rule**
   - **NEVER commit directly to `main` (or `master`).**
   - All day-to-day work happens on short-lived branches (`feat/*`, `fix/*`, `docs/*`, `chore/*`, `test/*`, `refactor/*`) branched from `dev`.
   - **The AI agent creates PRs; ONLY the human repository owner merges PRs.** Never call `merge_pull_request` or force-merge a PR automatically.
   - Only `dev`, `release/*`, or `hotfix/*` may merge into `main` via PR.
   - Follow atomic commits & PR checkpoints from [`docs/COMMIT_PLAN.md`](./docs/COMMIT_PLAN.md) using **Conventional Commits** (`type(scope): summary`), updating commit/PR status checkboxes as each completes.
9. **Figma PNG, Pure Tailwind CSS & Modern Theme Compliance Rule**
   - Before implementing any new UI screen, visually inspect the matching PNG designs in [`figma/design/`](./figma/design/README.md) using `read_file` and follow [`docs/DESIGN_SYSTEM.md`](./docs/DESIGN_SYSTEM.md).
   - **Use pure Tailwind CSS ONLY — do NOT install or use any third-party UI component library** (no `shadcn/ui`, Radix UI, MUI, Chakra, AntD, Mantine, DaisyUI, or Headless UI). Build clean, accessible, custom React primitives under `apps/web/src/components/ui/` styled exclusively with Tailwind CSS.
   - Every UI component must support **Light, Dark, and System** themes via semantic CSS tokens (`bg-background`, `text-foreground`, `bg-card`, `border-border`) — never hardcode raw hex/white/black backgrounds that break dark mode.

---

## 2. Workspace Plugins, Skills & Subagents

This repository ships 3 Antigravity workspace plugins under `.agents/plugins/`:

- **`.agents/plugins/git-commit-kit/`**: Enforces branch safety (blocks `git commit` on `main` via `PreToolUse` hook) and provides the `commit-workflow` skill.
- **`.agents/plugins/quality-security-kit/`**: Provides `code-review`, `security-review`, `testing-verification`, and `zero-ai-audit` skills plus `code-reviewer`, `security-auditor`, and `qa-tester` subagents.
- **`.agents/plugins/design-ui-kit/`**: Provides `figma-to-ui` and `theme-a11y-check` skills plus the `ui-builder` subagent.

Always invoke the relevant review/testing skill or subagent before opening or merging a PR.

---

## 3. Service Boundaries (Next.js vs. Python FastAPI)

Keep responsibilities cleanly separated — do not duplicate logic across both runtimes:

- **`apps/web` (Next.js App Router + TypeScript)**
  - UI components (**Pure Tailwind CSS** — zero UI component libraries + `next-themes`), routing, and responsive layout.
  - Supabase Auth (Email/Password + Google Sign-In) and session middleware.
  - Direct CRUD on simple user-owned tables via Supabase JS client (relying on Postgres RLS): `profiles`, `master_cvs`, `applications`, `watched_companies`, `notifications`, `quiz_attempts`.
  - Live client-side preview rendering of structured CV JSON alongside the split-screen editor.
  - Visible active-model + user-API attribution badges on every AI interaction.
- **`apps/api` (Python 3.12+ FastAPI)**
  - Verifies Supabase JWT on every protected endpoint via dependency injection.
  - Zero-AI JD matching engine (skill taxonomy normalization + TF-IDF/keyword overlap + experience/location rules).
  - Document engine: PDF/DOCX text extraction, **Typst** PDF compilation, **`python-docx`** DOCX generation.
  - Multi-provider BYOK LLM failover router via **LiteLLM** (`services/llm_router.py`) with cooldown tracking and structured Pydantic output validation.
  - Google Drive (`drive.file`) & Google Sheets (`spreadsheets`) OAuth token exchange, refresh, file upload, and sheet sync.
  - Company Intelligence enrichment (Wikidata/Wikipedia + website metadata + GitHub/ATS tech-stack extraction + 30-day Postgres cache).
  - Scheduled workers: 7-day job fetcher, 30-day field news aggregator, skill/tool demand aggregator, and Resend email digests.

---

## 4. Code & Engineering Standards

### Frontend (`apps/web`)
- Strict TypeScript (`"strict": true`). No `any` types for CV JSON, JD match responses, `ai_meta`, or API payloads — share canonical Zod schemas matching FastAPI Pydantic models.
- Keep Server Components as the default; use `"use client"` only for interactive editors, Kanban boards, quiz timers, theme toggle, and forms.
- Every AI button must show an opt-in badge + active primary model name, and every AI execution must display a live indicator reminding the user it is **their own API key** and showing the **active model name** (updating live on failover).

### Backend (`apps/api`)
- Use Pydantic v2 models for all request/response schemas and LLM structured outputs.
- Use `httpx.AsyncClient` with explicit timeouts and polite User-Agent headers for all external HTTP lookups; validate external URLs against SSRF (block private/loopback IP ranges).
- Isolate all business logic into service modules (`services/matcher.py`, `services/cv_renderer.py`, `services/company_intel.py`, `services/llm_router.py`, `services/drive_sync.py`).
- Escape all user CV strings before passing into Typst templates and jail Typst `--root` to the read-only template directory.

### Database (`supabase/`)
- All schema changes must be written as ordered SQL migration files under `supabase/migrations/`.
- Include RLS policies in the same migration that creates each table.
- Seed scripts (`supabase/seed/`) must be idempotent (`ON CONFLICT DO UPDATE` / `DO NOTHING`).

---

## 5. Testing, Review & Verification Expectations

Before marking any commit/PR ready for merge into `dev`:
1. **Zero-AI Smoke Test**: Verify the feature works end-to-end with `ai_enabled = false` and **no** BYOK API key stored.
2. **Multi-LLM Failover Test**: For AI endpoints, verify unit tests cover rate-limit (`429`) failover to key #2, cooldown skipping, and accurate `ai_meta` reporting.
3. **Backend Checks**: `ruff check`, `mypy`, `pytest`, and `bandit` pass with zero errors.
4. **Frontend Checks**: `tsc --noEmit`, `eslint`, `vitest`, and Playwright Zero-AI smoke tests pass; Light, Dark, and System themes verified visually.
5. **Security & Code Review**: Run `code-review` and `security-review` checklists (RLS, Vault isolation, no secret leaks, Typst escaping, `drive.file` scope).
