# Features & UX Specification — CareerCompass

This document details every user-facing page, workflow, manual action button, custom tags, `userdata.md` onboarding, and how the **Zero-AI-First** experience pairs with **Opt-In BYOK AI**.

---

## 1. Navigation & Information Architecture

1. **Dashboard** — Quick paste JD shortcut, active applications summary, recent job alerts, weak prep topics, and latest field news highlights.
2. **Master CV (`userdata.md`)** — Recommended **`userdata.md`** dropzone + free web-LLM prompt generator (ChatGPT / Gemini / Claude), Markdown ↔ Form toggle editor, PDF/DOCX fallback upload, custom tags, and Google Drive photo/backup sync.
3. **JD Studio** — Paste a JD → Instant Zero-AI Match Score + explicit action buttons (Company Info, CV Editor, Cover Letter, Tracker).
4. **Applications** — Interactive Table + Kanban tracker + custom **tags** (`remote`, `priority`, `referral`, `dream-company`, etc.) + CSV & Google Sheets sync.
5. **Jobs Feed** *(Phase 2)* — Last 7 days skill-matched postings + tagged Watched Companies alerts.
6. **Market & Career Hub** *(Phase 2)* — Local & Remote Top Companies, Job Platforms, In-Demand Roles/Tools/Skills, **5-Year Field Outlook**, and **Last-30-Days Field News**.
7. **Career Pathways & Higher Studies** *(Phase 2 — Strictly Zero-AI Functional Only)* — Post-graduation next career steps, local & abroad Masters/PhD destinations, international-student friendliness trends, approximate cost ranges, scholarships, and sample universities (with mandatory accuracy disclaimer).
8. **Prep Hub** *(Phase 3)* — Timed MCQ Tests, Practice Quizzes, tagged Interview Q&A Flashcards, and Score/Weak-Area Analytics.
9. **Settings** — Feature & AI Control Panel (toggles), Multi-LLM Failover Priority Chain, Theme, Google Drive Connection, and Alert Preferences.

---

## 1.5 Onboarding & Master Data Input (`userdata.md` First)

See full schema & prompt in [`docs/USERDATA_MD_SPEC.md`](./USERDATA_MD_SPEC.md):
1. **Recommended Path — Upload / Paste `userdata.md` (Zero-AI, Instant, Free)**:
   - Displays a clean **3-Step Card**:
     - Step 1: Click **`[Copy Prompt for ChatGPT / Gemini / Claude]`** (or **`[Download userdata.template.md]`**).
     - Step 2: Paste your existing CV / LinkedIn / career notes + our prompt into any free web LLM to generate `userdata.md`.
     - Step 3: Drop `userdata.md` into the upload box (or paste it directly) → instant zero-AI deterministic parsing populates your entire profile & Master CV in `<50ms` and backs up `userdata.md` to your Google Drive.
   - Switch seamlessly between **Structured Form Mode** and **Raw `userdata.md` Markdown Mode**, and download your updated `userdata.md` anytime.
2. **Alternative Path — Drop PDF / DOCX CV**: Extracts text locally (zero-AI) into an editable draft, or clicks optional `[Parse Uploaded CV with AI]` (BYOK).
3. **Alternative Path — Manual Form Builder**: Add/edit sections and bullets directly in the app.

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
   - Opens the **Company Intelligence Card**: What they do, founded year, HQ, estimated size, detected tech stack, website & careers link, `[Watch Company]`, and optional **`[AI Deep Research]`** (BYOK) for lesser-known startups.
2. **`[Tailor CV]`**
   - **Zero-AI**: `[Duplicate Master CV & Edit Manually]` with missing-keyword hints highlighted.
   - **Opt-In AI**: `[Generate Tailored CV with AI]` — reorders/reframes truthful Master CV bullets only.
3. **`[Cover Letter & Email]`**
   - **Zero-AI**: `[Use Free Template]` auto-filled with role, company, and matched skills.
   - **Opt-In AI**: `[Write Custom Cover Letter & Email]`.
4. **`[Deep AI Match]` (Opt-In AI)**: Detailed qualitative fit critique and concrete bullet suggestions.
5. **`[Save to Application Tracker]` (Zero-AI)**: Creates/updates an `applications` row with optional custom **tags** (`priority`, `remote`, `referral`, etc.).

---

## 4. Split-Screen CV Editor & Export

- **Left Pane (Structured Editor)**: Collapsible sections, drag-and-drop bullets, JD keyword coverage checklist, and Cover Letter/Email tabs.
- **Right Pane (Live LaTeX-Style Preview)**: Real-time printable white A4 sheet (stays crisp white even in Dark Mode) + template picker (`Classic LaTeX`, `Modern Clean`, `Compact Tech`).
- **Export Bar**: `[Download PDF]` (**Typst**), `[Download DOCX]` (**`python-docx`**), `[Save to Google Drive]` (`CareerCompass/{Company} - {Role}/`).

---

## 5. Custom App Tags (Cross-Cutting Feature)

Users can attach and filter by lightweight custom **tags** across the platform:
- **Master CVs**: Tag variants (`fullstack`, `backend`, `ai-engineer`, `remote-ready`).
- **Applications**: Tag cards/rows (`priority`, `dream-company`, `referral`, `follow-up`, `bd-local`, `apac-remote`) and filter Table/Kanban views + export tags to Google Sheets.
- **Watched Companies**: Tag companies (`dream`, `eu-sponsorship`, `remote-first`).
- **Prep Q&A Bookmarks**: Tag study flashcards (`system-design`, `must-review`, `asked-at-interview`).

---

## 6. Market & Career Hub (Phase 2 — Zero-AI-First)

1. **Top Companies (Local & Remote Tabs)** — Curated BD/IN/PK local tech employers + global remote employers with `[Watch Company]`.
2. **Job Platforms (Local & Remote Tabs)** — Explicit country/visa/timezone eligibility badges.
3. **In-Demand Roles, Current Tools & Skills** — Role-specific skills & tools backed by 30-day job counts + CV gap highlights.
4. **5-Year Field Outlook** — Growing specializations, emerging tools, AI impact, and global hiring trend + optional BYOK `[Generate My Personal 5-Year Career Plan]`.
5. **Latest Field News (Last 30 Days)** — Rolling 30-day feed (HN, GitHub Trending, RSS) + optional BYOK summary button.

---

## 7. Next Career Step, Local Govt/Bank/MNC & Higher Studies Explorer (Phase 2 — Strictly Zero-AI Only)

This entire module is **100% functional with zero AI calls** (no LLM buttons, no AI hallucinations).

- **Mandatory Top Disclaimer Banner (Always Visible)**:
  > *"Basic Informational Guide Only — Tuition ranges, visa policies, government/bank circular dates, age limits, scholarship eligibility, and university requirements change frequently and are NOT guaranteed to be 100% accurate. Use this as a starting roadmap and always verify directly on official government, bank, university, and immigration portals."*
- **1. Your Next Career Step**:
  - Deterministically maps the user's current stage (`Undergrad` / `Fresh Grad` / `Junior` / `Mid`), `country_code`, `primary_field`, skills, and certificates to structured next-step tracks: Industry Job, Local Govt / Bank / Enterprise / MNC, Local Masters, Abroad Masters, PhD, or Targeted Certifications.
- **2. Local Govt, Bank, Local Enterprise & MNC Pathways (Tabs by Sector)**:
  - Automatically checks if the user's degree/field/skills align with local public & corporate tracks in their country (starting with BD, IN, PK):
    - **Local Government Jobs**: Lists aligned government positions, cadres, and sections (e.g., BCS Technical/General Cadre, ICT Division / BCC Assistant Programmer, Ministry IT Officer, Teletalk portals; UPSC/NIC/PSU in India) with **where, when, and how to apply**, typical exam stages (MCQ → Written → Viva), and official circular portal links.
    - **Bank Jobs (Public & Private)**: Lists aligned positions (e.g., Bangladesh Bank AD/IT, BSC Senior Officer/Assistant Programmer, Private Bank MTO/Software/Cybersecurity; IBPS/SBI/RBI in India) with **where, when, and how to apply** and typical recruitment cycles.
    - **Local Enterprises & MNCs**: Curated local conglomerates, telecoms, fintechs, and multinational hubs hiring in the user's field (entry roles, MTO/Graduate Trainee tracks, typical hiring windows, and official career links).
- **3. Abroad & Local Higher Studies Explorer (Masters & PhD)**:
  - Filter by degree (`Masters` / `PhD`), budget range, field, and **International Student Trend** (`Becoming Easier`, `Welcoming`, `Competitive`, `Tightening`).
  - Country cards show: trend badge + note, post-study work visa overview, **approximate annual tuition & monthly living cost**, common scholarships (e.g., DAAD, Erasmus Mundus, MEXT, Fulbright, CSC), typical certificate/test expectations (IELTS/TOEFL, GRE, publications), and **"Matches your profile"** deterministic highlights based on the user's `userdata.md` skills & certifications.
  - Expandable **Sample Universities** list per country & field with direct links to official university admissions pages and government study portals, plus a `"Last Reviewed"` date badge on every card.

---

## 8. 7-Day Job Fetcher & Company Alerts (Phase 2)

- Rolling 7-day matched job feed + Watched Companies (Greenhouse, Lever, Ashby, Workable) + in-app bell & daily email digest + 1-click `[Prepare Application]` → JD Studio.

---

## 9. Job Preparation Hub (Phase 3 — Zero-AI-First)

- **MCQ Quizzes & Timed Tests**: Filter by field/skill/difficulty, instant zero-AI grading, explanations, score history, weak-topic analytics.
- **Tagged Interview Q&A Library**: Technical & behavioral flashcards with bookmarks, custom tags, and mastery status.
- **Optional BYOK Buttons**: `[Generate Custom Quiz from Saved JD]` and `[AI-Grade My Written Answer]`.
