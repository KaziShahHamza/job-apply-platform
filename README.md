# CareerCompass

An open, privacy-first, **Zero-AI-First** career & job application platform that helps candidates tailor CVs, research companies, track applications, discover local & remote opportunities, stay current on industry trends, and prepare for interviews — while keeping personal files in **their own Google Drive** and letting them **Bring Their Own LLM API Keys (BYOK)** with automatic multi-provider failover only when they want AI assistance.

---

## Core Design Principles

1. **Mostly Functional Without AI (Zero-AI-First)**
   - Every core workflow works completely without an LLM API key: portable **`userdata.md`** master profile import, manual structured CV editor, LaTeX-style PDF & ATS-safe DOCX export, instant deterministic JD match score, free cached company intelligence, cover-letter templates, tagged application tracker, Market & Career Hub, 7-day job fetcher, and Job Prep quizzes/Q&A.
2. **Portable Master `userdata.md` First**
   - Users are recommended to upload/drop a single clean **`userdata.md`** file (with built-in copyable prompts so they can generate it for free in ChatGPT, Gemini, or Claude web chat) — parsed deterministically in `<50ms` with **0 API tokens** and backed up to their Google Drive. Uploading a PDF/DOCX CV or filling the manual form also works seamlessly.
3. **Explicit User Control (No Hidden Automation)**
   - Nothing fires LLM calls automatically. Pasting a Job Description (JD) runs **only** an instant, free zero-AI match score. Generating tailored CVs, cover letters, deep AI match breakdowns, or AI company research happens only when the user clicks the corresponding button.
   - A global **`AI Features: ON / OFF`** master toggle and granular per-feature toggles live in Settings.
4. **Multi-Provider BYOK Failover & Clear User-API Attribution**
   - Users can configure **multiple LLM API keys** (Gemini, OpenAI, Anthropic, Groq, OpenRouter) in a custom priority order.
   - If the primary key hits a rate limit (`429`), quota exhaustion, or provider outage (`5xx`), the backend puts it in smart cooldown and **automatically fails over to the next configured key**.
   - Every AI action visibly reminds the user that **this is NOT the app's own AI — it is their own API key doing the work**, and displays the **exact active provider & model name** while running and on completion (including failover notices).
5. **Personal Data Ownership ("Own Drive")**
   - Structured profile & tracker metadata live in Supabase Postgres protected by Row-Level Security (RLS).
   - Sensitive files (`userdata.md` backup, uploaded source CVs, profile photos, generated PDFs/DOCX, cover letters, and synced Google Sheets) are stored directly in the user's own Google Drive using restricted `drive.file` access.
6. **Modern UI, Pure Tailwind CSS (No UI Libraries), Dark / Light / System Modes & Figma PNG Handoff**
   - Clean modern aesthetic built strictly with **pure Tailwind CSS** (zero third-party UI component libraries) + `next-themes` supporting **Light**, **Dark**, and **System** modes with zero theme flash.
   - Visual screen designs are saved as **Figma PNG images** under [`figma/design/`](./figma/design/README.md) and inspected directly before coding each UI screen.

---

## Feature Overview

- **Master `userdata.md` & CV Builder**: Recommended drag-and-drop `userdata.md` import (with 1-click copyable prompts for ChatGPT/Gemini/Claude + downloadable template), raw Markdown ↔ Form toggle editor, PDF/DOCX upload fallback, custom tags, and 1-click `userdata.md` export.
- **Split-Screen Tailoring Studio**: Structured JSON CV editor with live LaTeX-style preview, ATS-friendly PDF (**Typst**) and Word (**`python-docx`**) export, and 1-click Google Drive save.
- **JD Workspace & Company Intelligence**: Instant zero-AI match score on paste + manual buttons for **Company Info** (what they do, founded year, size, tech stack — free public lookup cached 30 days), **Tailored CV**, **Cover Letter / Email**, and **Deep AI Match**.
- **Tagged Application Tracker & Sheets Sync**: Interactive Table + Kanban board in Postgres with custom **tags** (e.g., `remote`, `priority`, `referral`, `dream-company`), tag filtering, CSV export, and 1-click sync to a Google Sheet in the user's Drive.
- **Market & Career Hub** *(Tech & Digital fields first; South Asia: BD/India/Pakistan + Global Remote, extensible globally)*:
  - Top local companies & top remote companies in the user's field.
  - Local job platforms & remote job platforms with country/visa/remote eligibility tags.
  - In-demand job roles, **current in-demand tools & skills per role**, and **5-Year Field Outlook** (where the field is heading).
  - Latest field news from the **last 30 days**.
- **Next Career Step, Local Govt/Bank/MNC & Higher Studies Explorer (Strictly Zero-AI Functional Only)**:
  - Post-graduation roadmap (Industry vs. Local Govt/Bank/MNC vs. Local/Abroad Masters & PhD) matched deterministically to the user's degree, skills, and certificates.
  - **Local Govt, Bank, Local Enterprise & MNC Pathways**: Lists aligned government positions/cadres/sections (e.g., BCS Technical/General, ICT Division/Assistant Programmer, UPSC/NIC/PSU), bank roles (e.g., Bangladesh Bank AD/IT, BSC Senior Officer, Private Bank MTO/IT, IBPS/SBI/RBI), and local enterprise/MNC graduate tracks — showing **where, when, and how to apply** with official links.
  - **Local & Abroad Higher Studies**: Curated directory of study destinations, international-student friendliness trends, approximate tuition & living cost ranges, common scholarships, and sample universities — always framed with a clear **"Informational Guide Only — verify manually on official portals"** disclaimer.
- **7-Day Job Fetcher & Company Alerts**: Polls public ATS boards (Greenhouse, Lever, Ashby, Workable) for watched companies + free public job APIs/RSS feeds, with in-app and email (Resend / AWS SES) digests.
- **Job Preparation Hub**: Curated MCQ quizzes, timed practice tests, instant zero-AI grading, score history, weak-topic analytics, and tagged Interview Q&A flashcards — plus optional BYOK buttons to generate JD-specific quizzes or grade written answers.

---

## Tech Stack

| Layer | Technology | Hosting |
| :--- | :--- | :--- |
| **Frontend & BFF** | Next.js (App Router), TypeScript, **Pure Tailwind CSS** (no UI libraries), `next-themes` | Vercel / Cloudflare Pages |
| **Backend API & Workers** | Python 3.12+, FastAPI, Pydantic, LiteLLM (multi-key failover), Typst, `python-docx` | Render Free → Hetzner VPS (Coolify/Docker) |
| **Database & Auth** | Supabase (PostgreSQL, Auth, Vault, RLS, `pg_cron`) | Supabase Cloud |
| **User File Storage** | User's Google Drive (`drive.file` + `spreadsheets` OAuth scopes) | Google Drive |
| **Email Alerts** | Resend / Brevo (Launch) → AWS SES (Scale) | Resend / AWS SES |
| **Testing & Quality** | Vitest, Playwright, `pytest`, `ruff`, `mypy`, `bandit`, `gitleaks` | GitHub Actions |

---

## Repository Structure

```text
job-apply-platform/
├── .agents/
│   └── plugins/
│       ├── git-commit-kit/       # Branch guard hook, commit-workflow skill & git rules
│       ├── quality-security-kit/ # Code review, security review, testing & zero-ai audit skills + subagents
│       └── design-ui-kit/        # Figma-to-UI & theme/a11y skills + ui-builder subagent
├── .github/
│   ├── workflows/                # CI, Security scanning, Branch/PR Guard
│   └── PULL_REQUEST_TEMPLATE.md  # Structured review & Zero-AI/Security checklist
├── .githooks/                    # Local pre-commit (blocks main & secrets) + Conventional Commit validator
├── figma/
│   └── design/                   # Figma PNG screen designs (Light & Dark) reviewed before UI coding
├── apps/
│   ├── web/                      # Next.js frontend & RLS-backed CRUD (Phase 1)
│   └── api/                      # Python FastAPI service (Phase 1)
├── supabase/
│   ├── migrations/               # SQL migrations, RLS policies, Vault helpers, pg_cron jobs (Phase 1)
│   └── seed/                     # Curated datasets & prep question bank (Phase 2–3)
├── docs/
│   ├── ARCHITECTURE.md           # System design, multi-LLM failover, security & deployment
│   ├── COMMIT_PLAN.md            # Atomic commit-by-commit & PR plan with checkboxes
│   ├── DATABASE.md               # Postgres schema, ER diagram, RLS, tags, failover & caching
│   ├── DEPLOYMENT_AND_SCALING.md # $0 launch, custom domain cutover & $12-$37/mo scaling playbook
│   ├── DESIGN_SYSTEM.md          # Modern UI tokens, pure Tailwind CSS, themes & Figma PNG workflow
│   ├── FEATURES_AND_UX.md        # Detailed feature specs, zero-AI vs AI matrix, toggles & UI flows
│   ├── GIT_AND_CI.md             # Gitflow-lite branching, PR ownership, CI & review gates
│   ├── PAGES_AND_TECH_MAP.md     # Complete page-by-page feature, Figma PNG & tech stack blueprint
│   └── USERDATA_MD_SPEC.md       # Recommended master userdata.md format & ChatGPT/Gemini/Claude prompt
├── AGENTS.md                     # AI coding agent & contributor rules and architectural invariants
├── PLAN.md                       # 3-phase build roadmap, milestones & acceptance criteria
└── README.md
```

---

## Documentation Index

- [`PLAN.md`](./PLAN.md) — 3-phase implementation roadmap, milestones, and acceptance criteria.
- [`docs/COMMIT_PLAN.md`](./docs/COMMIT_PLAN.md) — Atomic commit-by-commit & PR build sequence with checkboxes.
- [`docs/USERDATA_MD_SPEC.md`](./docs/USERDATA_MD_SPEC.md) — Recommended master `userdata.md` schema, round-trip parser, and copy-paste prompt for ChatGPT/Gemini/Claude.
- [`docs/PAGES_AND_TECH_MAP.md`](./docs/PAGES_AND_TECH_MAP.md) — Complete page-by-page feature, Zero-AI vs. BYOK AI, Figma PNG, and exact tech stack map.
- [`docs/DEPLOYMENT_AND_SCALING.md`](./docs/DEPLOYMENT_AND_SCALING.md) — \$0 launch setup, custom domain cutover, Google OAuth verification, and low-cost (\$12–\$37/mo) scaling playbook.
- [`AGENTS.md`](./AGENTS.md) — Engineering standards, non-negotiable architectural rules, and agent guidance.
- [`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md) — System architecture, multi-LLM failover router, security flows, and export pipelines.
- [`docs/DATABASE.md`](./docs/DATABASE.md) — Complete PostgreSQL schema, ER diagram, RLS policies, tags, and caching design.
- [`docs/DESIGN_SYSTEM.md`](./docs/DESIGN_SYSTEM.md) — Modern UI aesthetic, pure Tailwind CSS tokens, Dark/Light/System modes, BYOK model attribution badges, and Figma PNG handoff.
- [`docs/FEATURES_AND_UX.md`](./docs/FEATURES_AND_UX.md) — Detailed UX workflows, Zero-AI vs. Opt-In AI matrix, and module specs.
- [`docs/GIT_AND_CI.md`](./docs/GIT_AND_CI.md) — Gitflow-lite workflow, branch protection, PR ownership (agent creates PRs, maintainer merges), local hooks, CI, and review checklists.
- [`figma/design/README.md`](./figma/design/README.md) — Screen PNG checklist & naming convention for visual designs before coding.

---

## Tags & Topics
`nextjs` `fastapi` `python` `supabase` `postgresql` `tailwindcss` `typst` `byok` `zero-ai-first` `resume-builder` `job-tracker` `career-platform` `google-drive` `litellm`
