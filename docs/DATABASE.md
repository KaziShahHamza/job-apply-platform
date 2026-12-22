# Database Design — CareerCompass

All persistent structured data lives in **Supabase PostgreSQL** with strict **Row-Level Security (RLS)** on user-owned tables and **Supabase Vault** for encrypted secrets.

---

## 1. Entity Relationship Overview

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : has
    PROFILES ||--o{ USER_LLM_KEYS : configures
    PROFILES ||--o{ MASTER_CVS : owns
    PROFILES ||--o{ APPLICATIONS : tracks
    APPLICATIONS ||--o{ TAILORED_DOCUMENTS : links
    COMPANIES ||--o{ APPLICATIONS : referenced_by
    PROFILES ||--o{ WATCHED_COMPANIES : watches
    COMPANIES ||--o{ JOB_POSTINGS : posts
    PROFILES ||--o{ NOTIFICATIONS : receives
    PROFILES ||--o{ QUIZ_ATTEMPTS : takes
    QUIZ_ATTEMPTS ||--o{ QUIZ_ANSWERS : contains
    PREP_QUESTIONS ||--o{ QUIZ_ANSWERS : answered_in
```

---

## 2. User-Owned Tables (Strict RLS: `auth.uid() = user_id`)

### `profiles`
Stores user location, career track, preferences, Drive connection metadata, and feature toggles.
- `user_id` (`uuid`, PK, FK → `auth.users.id`)
- `full_name` (`text`)
- `country_code` (`text`, e.g., `BD`, `IN`, `PK`, `US`)
- `city` (`text`)
- `timezone` (`text`, e.g., `Asia/Dhaka`)
- `primary_field` (`text`, e.g., `software_engineering`, `ai_data`, `devops_cloud`, `ui_ux`, `product`, `qa`, `cybersecurity`)
- `target_roles` (`text[]`)
- `work_preferences` (`jsonb`: `{ "remote_only": bool, "open_to_relocation": bool, "work_auth_regions": ["BD", "GLOBAL_REMOTE"] }`)
- `feature_toggles` (`jsonb`):
  ```json
  {
    "ai_enabled": false,
    "ai_deep_match": true,
    "ai_cv_tailor": true,
    "ai_cover_letter": true,
    "ai_company_research": true,
    "ai_job_alert_scoring": false,
    "auto_save_drive": false
  }
  ```
- `google_drive_connected` (`boolean`, default `false`)
- `google_drive_folder_id` (`text`, nullable)
- `google_sheet_id` (`text`, nullable)
- `google_refresh_vault_id` (`uuid`, nullable — references Vault secret, never exposed to client via column grant / view)
- `alert_frequency` (`text`: `off` | `instant` | `daily`)
- `created_at`, `updated_at` (`timestamptz`)

### `user_llm_keys`
Metadata and priority-failover state for multiple BYOK keys; actual keys are stored encrypted in `vault.secrets`.
- `id` (`uuid`, PK)
- `user_id` (`uuid`, FK → `profiles.user_id`)
- `provider` (`text`: `gemini` | `openai` | `anthropic` | `groq` | `openrouter`)
- `label` (`text`, e.g., `"Personal Gemini Key"`, `"Backup Groq Key"`)
- `default_model` (`text`, e.g., `gemini/gemini-2.5-flash`)
- `key_hint` (`text`, e.g., `...8f2a`)
- `vault_secret_id` (`uuid`, server-only — never exposed to client)
- `priority_order` (`smallint`, `1, 2, 3...` — determines automatic failover order)
- `is_enabled` (`boolean`, default `true`)
- `cooldown_until` (`timestamptz`, nullable — set automatically on `429`/`402`/`5xx`)
- `last_error_code` (`text`, nullable — e.g., `rate_limited_429`, `quota_exceeded_402`, `invalid_key_401`)
- `last_used_at` (`timestamptz`, nullable)
- `created_at`, `updated_at` (`timestamptz`)

### `llm_failover_logs` *(Optional Non-Sensitive Diagnostics)*
Tracks provider switches so users can inspect why a failover happened (never stores prompts, responses, or keys).
- `id` (`uuid`, PK)
- `user_id` (`uuid`, FK)
- `feature` (`text`: `tailor_cv` | `cover_letter` | `deep_match` | `company_research` | `jd_quiz` | `grade_answer`)
- `used_provider` (`text`)
- `used_model` (`text`)
- `failover_events` (`jsonb`)
- `created_at` (`timestamptz`)

### `master_cvs`
Structured JSON and portable `userdata.md` representation of the user's master CV(s).
- `id` (`uuid`, PK)
- `user_id` (`uuid`, FK)
- `title` (`text`, e.g., `"Backend Engineer Master CV"`)
- `is_primary` (`boolean`)
- `import_source` (`text`: `userdata_md` | `manual` | `pdf_upload` | `docx_upload`)
- `cv_json` (`jsonb` — canonical schema: `basics`, `summary`, `experience[]`, `projects[]`, `education[]`, `skills[]`, `certifications[]`, `languages[]`)
- `userdata_md_text` (`text`, nullable — synced canonical `userdata.md` Markdown snapshot for round-trip editing & download)
- `tags` (`text[]`, default `'{}'` — e.g., `['fullstack', 'remote-ready', 'python']`)
- `photo_drive_file_id` (`text`, nullable)
- `source_cv_drive_file_id` (`text`, nullable)
- `userdata_md_drive_file_id` (`text`, nullable)
- `updated_at` (`timestamptz`)

### `applications`
Application tracker rows (powers Table View, Kanban Board, Tag Filtering, and Google Sheets Sync).
- `id` (`uuid`, PK)
- `user_id` (`uuid`, FK)
- `company_id` (`uuid`, nullable, FK → `companies.id`)
- `company_name` (`text`)
- `role_title` (`text`)
- `job_url` (`text`, nullable)
- `jd_text` (`text`)
- `location_type` (`text`: `remote` | `hybrid` | `onsite`)
- `status` (`text`: `saved` | `applied` | `interview` | `offer` | `rejected`)
- `tags` (`text[]`, default `'{}'` — user-defined tags e.g., `['priority', 'referral', 'dream-company', 'apac-remote']`)
- `instant_match_score` (`smallint`, 0–100)
- `instant_match_details` (`jsonb`: matched skills, missing skills, eligibility flags)
- `ai_match_details` (`jsonb`, nullable)
- `applied_at` (`timestamptz`, nullable)
- `follow_up_at` (`date`, nullable)
- `notes` (`text`)
- `sheet_row_index` (`int`, nullable)
- `created_at`, `updated_at` (`timestamptz`)

### `tailored_documents`
Job-specific CV JSON, cover letter, email draft, and Drive file references.
- `id` (`uuid`, PK)
- `user_id` (`uuid`, FK)
- `application_id` (`uuid`, FK → `applications.id` ON DELETE CASCADE)
- `template_id` (`text`: `classic_latex` | `modern_clean` | `compact_tech`)
- `cv_json` (`jsonb`)
- `cover_letter_md` (`text`, nullable)
- `email_draft_md` (`text`, nullable)
- `generated_by` (`text`: `manual` | `template` | `ai`)
- `drive_pdf_id` (`text`, nullable)
- `drive_docx_id` (`text`, nullable)
- `drive_cover_letter_id` (`text`, nullable)
- `updated_at` (`timestamptz`)

### `watched_companies`
Favorite companies monitored for new postings (Phase 2).
- `id` (`uuid`, PK)
- `user_id` (`uuid`, FK)
- `company_id` (`uuid`, nullable, FK → `companies.id`)
- `company_name` (`text`)
- `ats_type` (`text`: `greenhouse` | `lever` | `ashby` | `workable` | `custom`)
- `board_slug_or_url` (`text`)
- `role_keywords` (`text[]`)
- `tags` (`text[]`, default `'{}'` — e.g., `['dream', 'bd-local', 'eu-visa']`)
- `is_active` (`boolean`, default `true`)
- `created_at` (`timestamptz`)

### `notifications`
In-app alerts & email digest tracking (Phase 2).
- `id` (`uuid`, PK)
- `user_id` (`uuid`, FK)
- `type` (`text`: `watched_company_job` | `skill_match_job` | `system`)
- `title` (`text`)
- `body` (`text`)
- `job_posting_id` (`uuid`, nullable, FK → `job_postings.id`)
- `is_read` (`boolean`, default `false`)
- `emailed_at` (`timestamptz`, nullable)
- `created_at` (`timestamptz`)

### `quiz_attempts` & `quiz_answers` (Phase 3)
Tracks Job Prep Hub quizzes, timed scores, and weak-topic analytics.
- `quiz_attempts`: `id`, `user_id`, `mode` (`practice` | `timed` | `jd_custom`), `field`, `skills[]`, `difficulty`, `total_questions`, `correct_count`, `score_pct`, `duration_seconds`, `completed_at`.
- `quiz_answers`: `id`, `attempt_id` (FK), `question_id` (nullable FK → `prep_questions.id`), `custom_question_json` (nullable, for JD-generated quizzes), `selected_option`, `written_answer`, `is_correct`, `ai_feedback_json` (nullable).

### `user_qa_bookmarks` (Phase 3)
- `user_id` (`uuid`), `question_id` (`uuid`, FK → `prep_questions.id`), `status` (`bookmarked` | `to_review` | `confident`), `tags` (`text[]`, default `'{}'`), `updated_at`.

---

## 3. Shared Platform & Cached Tables (Read-Only for Authenticated Users; Writes via `service_role`)

### `companies` (30-Day Shared Intelligence Cache)
- `id` (`uuid`, PK)
- `slug` (`text`, UNIQUE)
- `name` (`text`)
- `domain` (`text`, UNIQUE, nullable)
- `description` (`text`)
- `industry` (`text`)
- `founded_year` (`smallint`, nullable)
- `employee_range` (`text`, e.g., `51-200`, `1000-5000`)
- `hq_country` (`text`)
- `hq_city` (`text`)
- `tech_stack` (`text[]`)
- `ats_type` (`text`, nullable)
- `ats_board_slug` (`text`, nullable)
- `github_org` (`text`, nullable)
- `sources` (`jsonb` — tracks Wikidata/website/GitHub/AI provenance)
- `refreshed_at` (`timestamptz`)

### `top_companies_directory` (Phase 2 — Market Hub)
Curated local & remote top employers by region and field.
- `id` (`uuid`, PK)
- `company_id` (`uuid`, FK → `companies.id`)
- `region_scope` (`text`: `BD` | `IN` | `PK` | `GLOBAL_REMOTE`)
- `fields` (`text[]`)
- `hiring_model` (`text`: `local` | `remote_worldwide` | `remote_apac` | `hybrid`)
- `notable_techs` (`text[]`)
- `careers_url` (`text`)
- `rank_weight` (`int`)

### `regional_platforms` (Phase 2 — Market Hub)
Curated local and remote job platforms with explicit eligibility metadata.
- `id` (`uuid`, PK)
- `name` (`text`)
- `url` (`text`)
- `scope` (`text`: `local` | `remote` | `both`)
- `supported_countries` (`text[]`, e.g., `['BD']`, `['IN']`, `['GLOBAL']`)
- `restricted_notes` (`text`, e.g., `"Many listings are US-only W2; filter by Worldwide"`)
- `fields` (`text[]`)
- `best_for` (`text`)

### `role_tools_skills` (Phase 2 — Market Hub)
Current in-demand tools & skills mapped to specific roles, enriched with live job-posting counts.
- `id` (`uuid`, PK)
- `field` (`text`)
- `role_name` (`text`, e.g., `"Full-Stack Engineer"`, `"AI/ML Engineer"`)
- `core_skills` (`jsonb`: `[{ "name": "TypeScript", "demand_score": 94, "trend": "rising" }]`)
- `in_demand_tools` (`jsonb`: `[{ "name": "Docker", "category": "DevOps", "demand_score": 89 }]`)
- `sample_job_count_30d` (`int`)
- `updated_at` (`timestamptz`)

### `field_outlooks` (Phase 2 — 5-Year Field Outlook)
Curated, structured 5-year trajectory per industry/field.
- `id` (`uuid`, PK)
- `field` (`text`, UNIQUE)
- `horizon_years` (`smallint`, default `5`)
- `summary` (`text`)
- `growing_specializations` (`jsonb`: `[{ "title": "...", "why": "..." }]`)
- `emerging_skills_tools` (`text[]`)
- `declining_or_commoditized` (`text[]`)
- `ai_impact_analysis` (`text`)
- `salary_and_remote_trend` (`text`)
- `reviewed_at` (`date`)

### `career_next_steps` (Phase 2 — Strictly Zero-AI Post-Graduation & Career Pathways)
Curated next-step pathways matched deterministically to the user's field, education stage, skills, and certifications.
- `id` (`uuid`, PK)
- `field` (`text`)
- `current_stage` (`text`: `undergrad` | `fresh_grad` | `junior` | `mid`)
- `pathway_type` (`text`: `industry_job` | `local_masters` | `abroad_masters` | `phd` | `certification_track`)
- `title` (`text`)
- `summary` (`text`)
- `recommended_skills` (`text[]`)
- `helpful_certificates` (`text[]`, e.g., `['IELTS 6.5+', 'GRE', 'AWS Cloud Practitioner']`)
- `estimated_timeline` (`text`, e.g., `"6–12 months prep"`)
- `reviewed_at` (`date`)

### `study_abroad_countries` (Phase 2 — Strictly Zero-AI Higher Studies Directory)
Curated informational guide of local & international study destinations (always shown with non-100%-accuracy disclaimer).
- `id` (`uuid`, PK)
- `country_code` (`text`, UNIQUE, e.g., `DE`, `FI`, `IT`, `JP`, `MY`, `CA`, `UK`, `US`, `AU`, `BD`, `IN`)
- `country_name` (`text`)
- `region` (`text`: `europe` | `north_america` | `asia_pacific` | `south_asia`)
- `degree_levels` (`text[]`, e.g., `['masters', 'phd']`)
- `student_trend` (`text`: `becoming_easier` | `welcoming` | `competitive` | `tightening`)
- `student_trend_note` (`text`, e.g., `"Low/no public tuition and expanded English-taught STEM programs"`)
- `post_study_work_note` (`text`, e.g., `"Up to 18-month job-seeker visa after graduation"`)
- `approx_tuition_usd_yr` (`text`, e.g., `"$0 – $3,000 (public)"`)
- `approx_living_usd_mo` (`text`, e.g., `"$900 – $1,200"`)
- `common_scholarships` (`text[]`, e.g., `['DAAD', 'Erasmus Mundus']`)
- `typical_requirements` (`jsonb`: `{ "english_tests": ["IELTS 6.5+"], "gre_needed": "rare", "notes": "..." }`)
- `strong_fields` (`text[]`)
- `official_portal_url` (`text`)
- `reviewed_at` (`date`)

### `study_universities` (Phase 2 — Strictly Zero-AI Sample Universities Directory)
- `id` (`uuid`, PK)
- `country_code` (`text`, FK → `study_abroad_countries.country_code`)
- `name` (`text`)
- `city` (`text`)
- `fields` (`text[]`)
- `degree_levels` (`text[]`, e.g., `['masters', 'phd']`)
- `approx_tuition_note` (`text`)
- `notable_for` (`text`)
- `official_url` (`text`)
- `reviewed_at` (`date`)

### `local_sector_pathways` (Phase 2 — Strictly Zero-AI Local Govt, Bank, Enterprise & MNC Pathways)
Curated local recruitment pathways matched deterministically to the user's `country_code`, `primary_field`, and skills (always shown with informational disclaimer).
- `id` (`uuid`, PK)
- `country_code` (`text`, e.g., `BD`, `IN`, `PK`)
- `sector` (`text`: `govt` | `bank` | `local_enterprise` | `mnc`)
- `organization_or_body` (`text`, e.g., `"Bangladesh Public Service Commission (BPSC)"`, `"Bangladesh Bank / Bankers' Selection Committee"`, `"Private Commercial Banks (MTO / IT)"`, `"Telecom & Local Enterprises"`, `"Global MNC Local Hubs"`)
- `aligned_fields` (`text[]`, e.g., `['software_engineering', 'ai_data', 'cybersecurity']`)
- `aligned_skills` (`text[]`)
- `positions_roles` (`text[]`, e.g., `['Assistant Programmer', 'ICT Officer', 'BCS Technical Cadre', 'Assistant Director (IT)', 'Senior Officer (IT)', 'MTO']`)
- `where_to_apply_url` (`text`, official recruitment/circular portal URL)
- `when_typically_open` (`text`, e.g., `"Annual circular (typically Q4–Q1) or rolling bank circulars"`)
- `how_to_apply_steps` (`text[]`, e.g., `['Watch official circular portal', 'Submit online application + fee', 'Prepare for MCQ/Written + Viva']`)
- `eligibility_summary` (`text`, e.g., `"B.Sc. in CSE/IT/EEE, age limit per latest official circular"`)
- `reviewed_at` (`date`)

### `job_postings` (Phase 2 — Rolling 7-Day Feed + 30-Day Demand Aggregation)
- `id` (`uuid`, PK)
- `external_hash` (`text`, UNIQUE — prevents duplicates across polls)
- `source` (`text`: `greenhouse` | `lever` | `ashby` | `workable` | `remotive` | `arbeitnow` | `remoteok` | `adzuna` | `hn`)
- `company_id` (`uuid`, nullable, FK → `companies.id`)
- `company_name` (`text`)
- `title` (`text`)
- `url` (`text`)
- `description_text` (`text`)
- `location_raw` (`text`)
- `region_eligibility` (`text[]`, e.g., `['GLOBAL_REMOTE']`, `['US_ONLY']`, `['BD']`)
- `extracted_skills` (`text[]`)
- `extracted_tools` (`text[]`)
- `posted_at` (`timestamptz`)
- `fetched_at` (`timestamptz`)

### `field_news_items` (Phase 2 — Rolling 30-Day News Feed)
- `id` (`uuid`, PK)
- `url_hash` (`text`, UNIQUE)
- `title` (`text`)
- `url` (`text`)
- `source_name` (`text`, e.g., `Hacker News`, `GitHub Trending`, `Anthropic Blog`, `Vercel Blog`)
- `fields` (`text[]`)
- `tags` (`text[]`)
- `excerpt` (`text`)
- `published_at` (`timestamptz`)

### `prep_questions` (Phase 3 — Curated Prep Bank)
- `id` (`uuid`, PK)
- `type` (`text`: `mcq` | `qa`)
- `field` (`text`)
- `role_tags` (`text[]`)
- `skills` (`text[]`)
- `difficulty` (`text`: `junior` | `mid` | `senior`)
- `question` (`text`)
- `options_json` (`jsonb`, nullable for `qa`)
- `correct_option` (`text`, nullable for `qa`)
- `explanation_or_answer` (`text`)
- `created_at` (`timestamptz`)

---

## 4. Key Indexes & Maintenance

- GIN indexes on array columns: `master_cvs(tags)`, `applications(tags)`, `watched_companies(tags)`, `job_postings(extracted_skills)`, `job_postings(region_eligibility)`, `field_news_items(fields)`, `prep_questions(skills)`.
- B-Tree indexes on `job_postings(posted_at DESC)` and `field_news_items(published_at DESC)` for fast 7-day and 30-day window queries.
- `pg_cron` retention cleanup:
  - Archive/prune `job_postings` older than 30 days (keep 7 days active in job feed, 30 days for skill-demand stats).
  - Prune `field_news_items` older than 35 days (display rolling last 30 days).
  - Recompute `role_tools_skills.sample_job_count_30d` daily.

---

## 5. RLS Policy Pattern

```sql
-- Example for every user-owned table
ALTER TABLE applications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own applications"
  ON applications
  FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Example for shared reference/cache tables
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can read companies"
  ON companies
  FOR SELECT
  TO authenticated
  USING (true);
```
