# Master `userdata.md` Specification & Web-LLM Prompt Guide

**Recommended Onboarding Method (Zero-AI-First, 100% Free, Zero Vendor Lock-In)**

Instead of manually typing dozens of form fields or paying API tokens to parse a messy PDF, the platform **recommends** that every user maintain a single portable **`userdata.md`** Markdown file containing all of their career information.

Users can generate their `userdata.md` once for free using **ChatGPT, Gemini, or Claude web chat** with our built-in copyable prompt, drop `userdata.md` into the platform, and our deterministic Python parser imports everything in `< 50ms` (**0 LLM tokens used**).

---

## 1. How It Works (Round-Trip Portable Architecture)

1. **Generate (Optional, Free Web Chat)**: On `/cv` (or Onboarding), the user clicks **`[Copy Prompt for ChatGPT / Gemini / Claude]`** or **`[Download userdata.template.md]`**. They paste the prompt + their old CV / LinkedIn text / personal notes into any free web LLM and save the output as `userdata.md`.
2. **Upload / Drop into Platform (`POST /api/cv/import-md`)**:
   - FastAPI parses the YAML frontmatter + standardized `##` Markdown sections deterministically (`services/userdata_md_parser.py` — zero AI required).
   - Populates `profiles` (location, field, target roles, remote eligibility) and `master_cvs.cv_json`.
   - Saves a backup copy of `userdata.md` to the user's own Google Drive (`JobApplyPlatform/userdata.md`) when Drive is connected.
3. **Edit Either Way**: Users can update their info using the **Structured Form Editor**, the **Raw `userdata.md` Markdown Editor**, or by dropping an updated `userdata.md` file later.
4. **Export Anytime**: 1-click **`[Download userdata.md]`** regenerates the clean Markdown file from `master_cvs.cv_json` so the user always owns their canonical data in plain text.

---

## 2. Canonical `userdata.md` Format

```markdown
---
schema_version: "1.0"
full_name: "Alex Rahman"
headline: "Full-Stack Software Engineer (Next.js, Python, PostgreSQL)"
email: "alex@example.com"
phone: "+880-1700-000000"
country_code: "BD"
city: "Dhaka"
timezone: "Asia/Dhaka"
primary_field: "software_engineering"
target_roles:
  - "Full-Stack Engineer"
  - "Backend Engineer"
  - "Frontend Engineer"
work_authorization:
  remote_only: false
  open_to_relocation: true
  eligible_regions: ["BD", "GLOBAL_REMOTE", "APAC_REMOTE"]
tags: ["fullstack", "remote-ready", "nextjs", "python"]
links:
  github: "https://github.com/alexrahman"
  linkedin: "https://linkedin.com/in/alexrahman"
  portfolio: "https://alexrahman.dev"
---

## Summary
Product-focused full-stack engineer with 3+ years of experience building scalable web applications in TypeScript, Next.js, Python FastAPI, and PostgreSQL.

## Skills & Tools
- **Languages**: TypeScript, Python, SQL, JavaScript
- **Frameworks**: Next.js, React, FastAPI, Tailwind CSS
- **Databases**: PostgreSQL, Supabase, Redis
- **DevOps & Tools**: Docker, GitHub Actions, Linux, Playwright, Vitest, Pytest

## Experience

### Senior Full-Stack Developer | Acme Tech | Dhaka, BD (Hybrid)
*2024-02 – Present*
- Built a multi-tenant analytics dashboard in Next.js and FastAPI serving 15,000+ monthly users.
- Reduced PostgreSQL report query latency by 62% via composite indexing and materialized views.
- Led CI/CD migration to GitHub Actions, cutting deployment time from 22 minutes to 4 minutes.

### Junior Software Engineer | Beta Labs | Remote (APAC)
*2022-06 – 2024-01*
- Developed REST APIs in Python FastAPI and automated pytest suites covering 88% of core endpoints.
- Implemented responsive UI components in pure Tailwind CSS with full dark mode support.

## Projects

### OpenTracker | Next.js, PostgreSQL, Docker
*https://github.com/alexrahman/opentracker*
- Built an open-source application tracker with CSV and Google Sheets sync used by 400+ job seekers.

## Education

### B.Sc. in Computer Science & Engineering | Example University
*2018-09 – 2022-05 | CGPA: 3.72/4.00*
- Relevant Coursework: Distributed Systems, Database Management, Algorithms.

## Certifications
- AWS Certified Cloud Practitioner (2024)

## Languages
- English (Fluent), Bengali (Native)
```

---

## 3. Built-In Copyable Prompt for Users (ChatGPT / Gemini / Claude Web Chat)

The Master CV & Onboarding screens include a **`[Copy Prompt]`** card containing this ready-to-use prompt:

````text
I want to create my master career file (`userdata.md`) for Job Apply Platform.
Read the raw CV / resume / LinkedIn details I paste below and output ONLY a clean Markdown file following the exact schema below.

STRICT RULES:
1. Do NOT invent or fabricate any job titles, companies, dates, degrees, metrics, or skills not present in my text.
2. Keep the YAML frontmatter keys exact (`schema_version`, `full_name`, `headline`, `email`, `phone`, `country_code`, `city`, `timezone`, `primary_field`, `target_roles`, `work_authorization`, `tags`, `links`).
3. Use `primary_field` from: `software_engineering`, `ai_data`, `devops_cloud`, `ui_ux`, `product`, `qa`, `cybersecurity`.
4. Format every Experience entry as:
   `### Role Title | Company Name | Location`
   `*YYYY-MM – YYYY-MM (or Present)*`
   followed by concise impact bullet points starting with `- `.
5. Format every Project entry as:
   `### Project Name | Tech1, Tech2`
   `*URL (optional)*`
   followed by bullet points starting with `- `.
6. Output the entire file inside a single ```markdown code block so I can save it directly as `userdata.md`.

Here is my raw CV / career information:
[PASTE YOUR CV, LINKEDIN PROFILE, OR NOTES HERE]
````

---

## 4. Alternative Input Methods (Supported Alongside `userdata.md`)

| Priority | Method | Zero-AI? | Best For |
| :---: | :--- | :---: | :--- |
| **1 (Recommended)** | **Upload / Paste `userdata.md`** (generated free via ChatGPT/Gemini/Claude prompt or hand-edited) | Yes (0 tokens) | Fastest, cleanest, 100% accurate structured import & portable backup |
| **2** | **Upload Existing PDF / DOCX CV** | Yes (raw text extract) + Optional BYOK `[Parse with AI]` | Users who only have a PDF/DOCX right now |
| **3** | **Manual Form Editor** | Yes (0 tokens) | Quick edits or building a CV from scratch inside the app |
