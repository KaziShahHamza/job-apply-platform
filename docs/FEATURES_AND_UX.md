# Features & UX Specification — Job Apply Platform

This document details every user-facing page, workflow, manual action button, and how the **Zero-AI-First** experience pairs with **Opt-In BYOK AI**.

---

## 1. Navigation & Information Architecture

1. **Dashboard** — Quick paste JD shortcut, active applications summary, recent job alerts, weak prep topics, and latest field news highlights.
2. **Master CV** — Structured profile & CV builder, photo upload (Drive), and optional PDF/DOCX import.
3. **JD Studio** — Paste a JD → Instant Zero-AI Match Score + explicit action buttons (Company Info, CV Editor, Cover Letter, Tracker).
4. **Applications** — Interactive Table + Kanban tracker + CSV & Google Sheets sync.
5. **Jobs Feed** *(Phase 2)* — Last 7 days skill-matched postings + Watched Companies alerts.
6. **Market & Career Hub** *(Phase 2)* — Local & Remote Top Companies, Job Platforms, In-Demand Roles/Tools/Skills, **5-Year Field Outlook**, and **Last-30-Days Field News**.
7. **Prep Hub** *(Phase 3)* — Timed MCQ Tests, Practice Quizzes, Interview Q&A Flashcards, and Score/Weak-Area Analytics.
8. **Settings** — Feature & AI Control Panel (toggles), BYOK LLM Keys, Google Drive Connection, and Alert Preferences.

---

## 2. Settings: Feature & AI Control Panel, Theme & Multi-LLM Failover

### 2.1 Appearance (Dark / Light / System)
- Persistent theme selector in the top navbar and Settings (`Light` | `Dark` | `System`) powered by `next-themes` with zero flash-of-unstyled-theme (FOUC).
- All screens follow [`docs/DESIGN_SYSTEM.md`](./DESIGN_SYSTEM.md) using **pure Tailwind CSS** (no UI libraries) and matching Figma PNG designs in [`figma/design/`](../figma/design/README.md).

### 2.2 Multi-LLM BYOK Priority Chain & User-API Transparency
- Users can add **multiple API keys** across providers (`Gemini`, `Groq`, `OpenRouter`, `OpenAI`, `Anthropic`) and drag-and-drop their **failover priority** (`#1 Primary` → `#2 Backup` → `#3 Fallback`).
- Each key card shows: Provider, Model Name, masked hint (`...8f2a`), status (`Ready`, `Cooldown: 45s left`, or `Invalid Key`), `[Test Connection]`, and an enable/disable switch.
- **Persistent User-API Reminder & Active Model Display**:
  - Every AI panel displays a clear notice: **"Your Own API Key · This app does not provide built-in AI; requests run directly on your configured API key."**
  - While an AI request is running, a live status pill displays the exact model currently executing:
    - Normal: `Running via YOUR Gemini API · gemini-2.5-flash`
    - Automatic Failover: `Gemini rate limit hit → Switched to YOUR Groq API · llama-3.3-70b-versatile`
  - Every AI-generated output card retains a compact attribution chip (`Generated with YOUR API · <model>`) so users always know which key & model produced it.

### 2.3 Feature & AI Toggles

Users have full control over what runs and whether AI is used at all:

| Control | Default | Behavior |
| :--- | :--- | :--- |
| **Master AI Mode** | `OFF` (until user adds a key & enables) | When `OFF`, all BYOK AI buttons are hidden or clearly marked disabled; the entire app runs 100% zero-AI. |
| **AI Deep JD Match** | `ON` (when Master AI is ON) | Enables `[Deep AI Match Breakdown]` button on JD Studio. |
| **AI CV Tailoring** | `ON` (when Master AI is ON) | Enables `[Tailor CV with AI]` button on JD Studio. |
| **AI Cover Letter & Email** | `ON` (when Master AI is ON) | Enables `[Generate Cover Letter / Email with AI]` button. |
| **AI Company Deep Research** | `ON` (when Master AI is ON) | Enables `[AI Deep Research]` inside the Company Info card. |
| **AI Background Job Scoring** | `OFF` | Opt-in toggle for Phase 2 background alerts to use user's BYOK key (off by default to protect user's API quota). |
| **Auto-Save Exports to Drive** | `OFF` | When `OFF`, exporting downloads locally and shows a manual `[Save to Drive]` button. |

---

## 3. JD Studio Workflow (Core Feature)

### Step 1: Paste JD → Instant Free Match Score (Zero AI)
- User pastes the JD text (and optionally URL / company / role; Python auto-extracts company & role hints if blank).
- Immediately computes and displays (in `< 200ms`, **0 LLM tokens**):
  - **Overall Match Score (0–100)**
  - **Matched Skills & Tools** (green chips)
  - **Missing / Gap Skills** (amber/red chips)
  - **Experience & Eligibility Check** (e.g., `"Requires 3+ yrs (your CV: 2.5 yrs)"`, `"Warning: JD mentions US-only authorization"` or `"Eligible: Worldwide Remote"`).

### Step 2: Explicit User-Clicked Action Bar
Nothing else executes until the user clicks a button:

1. **`[Fetch Company Info]` (Zero-AI, Free, Cached 30 Days)**
   - Opens the **Company Intelligence Card**:
     - What the company does (concise overview)
     - Founded year, HQ, and estimated company size
     - Detected tech stack (from JD + public GitHub org + ATS postings)
     - Website & careers link + `[Watch Company]` button
   - Inside the card, if the company is a small/local startup with sparse public data, an optional **`[AI Deep Research]`** button (BYOK) can enrich it on demand.
2. **`[Tailor CV]`**
   - **Zero-AI Button**: `[Duplicate Master CV & Edit Manually]` → opens the split-screen editor pre-loaded with missing-keyword hints highlighted in a side panel so the user can edit manually.
   - **Opt-In AI Button**: `[Generate Tailored CV with AI]` → reorders/reframes truthful Master CV bullets to match the JD and opens the result in the same split-screen editor for full manual review.
3. **`[Cover Letter & Email]`**
   - **Zero-AI Button**: `[Use Free Template]` → fills structured professional templates (short cold email, formal cover letter, recruiter message) using the user's matched skills, company name, and role.
   - **Opt-In AI Button**: `[Write Custom Cover Letter & Email]` → generates tailored email + cover letter via BYOK LLM, editable inline.
4. **`[Deep AI Match]` (Opt-In AI)**
   - Detailed qualitative critique: why the user is a strong/weak fit, recruiter screening risks, and concrete bullet-point suggestions.
5. **`[Save to Application Tracker]` (Zero-AI)**
   - Creates or updates an `applications` row linked to the tailored CV, cover letter, match score, and company card.

---

## 4. Split-Screen CV Editor & Export

- **Left Pane (Structured Editor)**:
  - Collapsible sections: Header & Links, Summary, Experience, Projects, Skills, Education, Certifications.
  - Drag-and-drop reordering of sections and bullets; inline rich formatting (bold/italic/links).
  - Optional JD Keyword Checklist sidebar showing which JD keywords are now covered in the CV.
- **Right Pane (Live LaTeX-Style Preview)**:
  - Real-time preview of the CV formatted in clean academic/ATS typography.
  - Template picker (`Classic LaTeX`, `Modern Clean`, `Compact Tech`), font size & margin density controls.
- **Export Bar**:
  - `[Download PDF]` (compiled via **Typst** in Python for crisp, LaTeX-grade vector PDF)
  - `[Download DOCX]` (generated via **`python-docx`** for clean, editable Word output)
  - `[Save to Google Drive]` (saves into `JobApplyPlatform/{Company} - {Role}/` in user's own Drive)

---

## 5. Market & Career Hub (Phase 2 — Zero-AI-First)

Personalized automatically from the user's `country_code`, `primary_field`, and `target_roles` (with filters to explore other fields/regions):

1. **Top Companies (Local & Remote Tabs)**
   - **Local Top Companies**: Curated top tech/digital employers in the user's country (starting with Bangladesh, India, Pakistan) with tech stacks, careers links, and `[Watch Company]`.
   - **Top Remote Companies**: Vetted global/APAC-friendly remote employers known to hire internationally.
2. **Job Platforms (Local & Remote Tabs)**
   - Curated local boards + remote boards with explicit eligibility tags (e.g., `Hires from BD/IN`, `Worldwide Async`, `EOR Supported`, `Watch out for US-only filter`).
3. **In-Demand Roles, Current Tools & Skills**
   - Role selector (e.g., Backend Engineer, Frontend Engineer, AI Engineer, DevOps, Product Designer).
   - Displays **current in-demand skills** AND **current in-demand tools/frameworks** for each role, backed by live 30-day job-posting frequency counts and trend indicators (`Rising`, `Stable`, `High Demand`).
   - Highlights which in-demand tools/skills are already in the user's Master CV vs. recommended to learn next.
4. **5-Year Field Outlook ("Where Your Field Is Heading")**
   - Structured outlook card for the user's field over the next 5 years:
     - Growing specializations & emerging roles
     - Emerging tools & skills gaining traction
     - Skills becoming commoditized/automated
     - How AI is reshaping day-to-day work in this field
     - Global & remote hiring trend outlook
   - Optional BYOK button: `[Generate My Personal 5-Year Career Plan]`.
5. **Latest Field News (Last 30 Days)**
   - Rolling 30-day feed of news, major releases, and new tools in the user's field & tech stack (pulled from Hacker News, GitHub Trending, and curated tech/AI RSS feeds).
   - Filterable by tag/tool; optional BYOK button `[Summarize This Month's News for My Stack]`.

---

## 6. 7-Day Job Fetcher & Company Alerts (Phase 2)

- **7-Day Feed**: Displays freshly posted jobs from the last 7 days matching the user's skills and location/remote eligibility.
- **Watched Companies**: Users add favorite companies (from the directory or by pasting a Greenhouse/Lever/Ashby/Workable careers URL) and choose alert frequency (`Off`, `Instant`, `Daily Digest`).
- **One-Click Action**: Clicking `[Prepare Application]` on any job opens it directly in **JD Studio** with JD, URL, and company pre-filled.

---

## 7. Job Preparation Hub (Phase 3 — Zero-AI-First)

- **MCQ Quizzes & Timed Tests**:
  - Choose field, specific skills/tools, difficulty (`Junior`, `Mid`, `Senior`), and mode (`Practice` with immediate explanations vs. `Timed Test`).
  - Instant zero-AI scoring, detailed answer explanations, and saved attempt history.
- **Interview Q&A Library**:
  - Technical & behavioral questions with structured model answers, flashcard flip mode, search/filter, and mastery status (`To Review`, `Confident`).
- **Results & Readiness Analytics**:
  - Score trend chart over time, per-skill accuracy breakdown, and auto-surfaced **Weak Topics** with 1-click `[Practice Weak Topics]`.
- **Optional BYOK Buttons**:
  - `[Generate Custom Quiz from a Saved Application's JD]`
  - `[AI-Grade My Written Answer]` (rubric feedback on clarity, technical accuracy, and missing points).
