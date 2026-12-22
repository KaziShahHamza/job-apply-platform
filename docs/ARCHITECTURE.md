# System Architecture — Job Apply Platform

## 1. High-Level System Overview

The platform uses a **two-service monorepo** backed by **Supabase** (PostgreSQL + Auth + Vault) and each user's own **Google Drive**:

```mermaid
flowchart TB
    User["User Browser"]

    subgraph WebLayer["Frontend & BFF (Vercel)"]
        NextJS["Next.js App Router\nUI, Live CV Preview, Tracker, Quiz UI"]
    end

    subgraph DataLayer["Supabase Cloud"]
        SupaAuth["Supabase Auth\nEmail/Pass + Google Sign-In"]
        SupaDB["PostgreSQL + RLS\nProfiles, CVs, Tracker, Market, Prep"]
        SupaVault["Supabase Vault\nEncrypted BYOK Keys & OAuth Tokens"]
        SupaCron["pg_cron\nScheduled Triggers"]
    end

    subgraph ApiLayer["Python Backend (Render / Railway)"]
        FastAPI["FastAPI Service\nJWT Verified"]
        Matcher["Zero-AI Matcher\nSkill Taxonomy + TF-IDF"]
        DocEngine["Document Engine\nTypst PDF + python-docx"]
        CompIntel["Company Intelligence\nWikidata + Web + GitHub"]
        LLMRouter["LiteLLM Failover Router\nPriority Chain + Cooldowns"]
        Workers["Ingestion Workers\n7-Day Jobs + 30-Day News + Demand"]
    end

    subgraph External["External Services"]
        GDrive["User's Google Drive\ndrive.file + spreadsheets"]
        LLMProviders["User's LLM Provider\nGemini / OpenAI / Anthropic / Groq / OpenRouter"]
        PublicSources["Public Sources\nATS APIs, Job APIs, Wikidata, RSS, HN, GitHub"]
        Resend["Resend Email API"]
    end

    User --> NextJS
    NextJS --> SupaAuth
    NextJS -- "Direct CRUD (RLS)" --> SupaDB
    NextJS -- "Bearer JWT" --> FastAPI

    FastAPI --> SupaDB
    FastAPI --> SupaVault
    SupaCron --> Workers
    Workers --> SupaDB
    Workers --> PublicSources
    Workers --> Resend

    FastAPI --> Matcher
    FastAPI --> DocEngine
    FastAPI --> CompIntel
    FastAPI --> LLMRouter

    DocEngine --> GDrive
    CompIntel --> PublicSources
    LLMRouter --> LLMProviders
```

---

## 2. Service Responsibility Split

### Next.js (`apps/web`)
- Renders all pages (Dashboard, Master CV Builder, JD Workspace, Split-Screen CV Editor, Application Tracker, Market & Career Hub, Job Feed, Job Prep Hub, Settings).
- Manages Supabase Auth sessions and passes the user's Supabase JWT in `Authorization: Bearer <token>` when calling FastAPI.
- Executes simple CRUD directly against Supabase Postgres protected by Row-Level Security (RLS).
- Renders a fast, responsive HTML/CSS live preview of the structured CV JSON that closely mirrors the Typst PDF templates.

### Python FastAPI (`apps/api`)
- Validates every user request's Supabase JWT before accessing any user data or secrets.
- Owns all compute-heavy, document, scraping, and AI responsibilities:
  - **Zero-AI JD Matcher**: Skill normalization, alias mapping (e.g., `Next.js` ↔ `NextJS`, `Postgres` ↔ `PostgreSQL`), TF-IDF cosine similarity, experience-year gap detection, and region/remote eligibility parsing.
  - **Document Pipeline**: Text extraction from uploaded PDF/DOCX (`pymupdf`, `python-docx`), safe template escaping, **Typst** CLI compilation to PDF, and **`python-docx`** generation for ATS-friendly Word files.
  - **Company Intelligence**: Checks the shared 30-day Postgres `companies` table first; on cache miss, queries Wikidata/Wikipedia, scrapes public homepage/meta tags, and inspects GitHub org/ATS postings for tech stack signals.
  - **Multi-LLM BYOK Failover Router (`services/llm_router.py`)**:
    - Loads the user's enabled keys from `user_llm_keys` ordered by `priority_order ASC`, skipping any key whose `cooldown_until > now()`.
    - Decrypts only the candidate key from Supabase Vault into memory for the single attempt and invokes **LiteLLM** with strict Pydantic JSON schemas.
    - On `429` (rate limit), `402` (quota/credit exhausted), or transient `500/502/503/529` errors: sets `cooldown_until` (respecting `Retry-After` or progressive 60s → 5m → 15m backoff), records a failover event, and **automatically retries the next key in the priority chain**.
    - Every AI endpoint returns standardized attribution metadata so the frontend always displays the exact active model and reminds the user it is their own API key:
      ```json
      {
        "data": { "...": "..." },
        "ai_meta": {
          "is_user_api": true,
          "provider": "groq",
          "model": "llama-3.3-70b-versatile",
          "key_label": "My Groq Free Tier",
          "failover_events": [
            {
              "provider": "gemini",
              "model": "gemini-2.5-flash",
              "reason": "rate_limited_429",
              "cooldown_seconds": 60
            }
          ]
        }
      }
      ```
    - Streaming/SSE progress events (`attempting`, `failover`, `completed`) let the UI display live updates such as `"Running with YOUR Gemini key (gemini-2.5-flash)..."` and `"Gemini hit rate limit → switched to YOUR Groq key (llama-3.3-70b-versatile)"`.
  - **Google Drive & Sheets Sync**: Handles Google OAuth callback, stores encrypted refresh tokens in Vault, uploads PDFs/DOCX/photos into `JobApplyPlatform/`, and syncs application rows to a dedicated Google Sheet.
  - **Scheduled Workers**: 7-day job polling (Greenhouse, Lever, Ashby, Workable + free job APIs), 30-day field news aggregation (RSS, Hacker News, GitHub Trending), skill/tool demand calculation, and Resend email notifications.

---

## 3. Core Request Flows

### 3.1 JD Paste → Zero-AI Instant Match → Manual Opt-In Actions

```mermaid
sequenceDiagram
    actor User
    participant Web as Next.js UI
    participant API as FastAPI
    participant DB as Supabase Postgres
    participant Vault as Supabase Vault
    participant LLM as User's LLM (via LiteLLM)

    User->>Web: Pastes JD text
    Web->>API: POST /api/match/instant (JD + master_cv_id)
    API->>DB: Fetch user's master_cv JSON
    API->>API: Run Zero-AI Skill + TF-IDF + Eligibility Matcher (<200ms)
    API-->>Web: Return Match Score, Matched/Missing Skills, Flags
    Web-->>User: Display Score + Manual Action Buttons (0 AI tokens used)

    opt User clicks "Fetch Company Info"
        User->>Web: Clicks [Fetch Company Info]
        Web->>API: POST /api/company/intel (company_name, domain)
        API->>DB: Check 30-day cached companies table
        alt Cache Miss
            API->>API: Fetch Wikidata + Website + GitHub/ATS tech stack
            API->>DB: Upsert into shared companies cache
        end
        API-->>Web: Company card (founded, size, description, tech stack)
    end

    opt User clicks "Tailor CV with AI" (requires AI ON + BYOK key)
        User->>Web: Clicks [Tailor CV with AI]
        Web->>API: POST /api/ai/tailor-cv (jd, master_cv_id)
        API->>Vault: Decrypt user's BYOK key in memory
        API->>LLM: Structured prompt (reframe truthful experience only)
        LLM-->>API: Validated Tailored CV JSON
        API->>DB: Save to tailored_documents
        API-->>Web: Open Split-Screen CV Editor with Tailored JSON
    end
```

---

## 4. Security & Privacy Architecture

### 4.1 Hybrid Data Ownership Model
- **What lives in Supabase Postgres (RLS-isolated per user)**:
  - Structured CV JSON (needed for instant JD matching, live editing, and skill gap analysis).
  - Application tracker rows, watched companies, quiz history, and feature toggle settings.
- **What lives strictly in the User's Google Drive (`drive.file` scope)**:
  - Original uploaded CV files (PDF/DOCX).
  - Profile photos.
  - Generated tailored CV PDFs, DOCX files, and cover letters.
  - Synced Application Tracker Google Sheet.
- **Why `drive.file` scope?**: Google restricts `drive.file` tokens so the application can **only** view and modify files/folders it explicitly created. It cannot read any other personal files in the user's Google Drive, and it greatly simplifies Google OAuth verification.

### 4.2 BYOK Secret Protection
- Keys are submitted over HTTPS to FastAPI (`POST /api/secrets/llm-key`), never stored in plaintext columns or browser `localStorage`.
- FastAPI stores the secret via Supabase Vault (returning only a `vault_secret_id` + masked last-4 preview like `sk-...8f2a` stored in `user_llm_keys`).
- All FastAPI endpoints check `profiles.feature_toggles.ai_enabled` before decrypting any key.

### 4.3 Export Engine Security (Typst & DOCX)
- User-edited CV strings are strictly sanitized/escaped before populating Typst template variables (preventing arbitrary Typst directives or file-system reads).
- Typst runs with `--root` jailed to the read-only template directory inside the FastAPI container.

---

## 5. Deployment Topology

- **Frontend (`apps/web`)**: Deployed on **Vercel** with automatic preview deployments on PRs.
- **Backend (`apps/api`)**: Dockerized FastAPI container (Python 3.12-slim + static `typst` binary ~30MB) deployed on **Render** or **Railway**.
- **Database & Scheduling**: **Supabase Cloud** (`pg_cron` invokes authenticated internal FastAPI worker endpoints via shared cron secret, or Render Cron Jobs trigger Python CLI worker tasks).
- **Email**: **Resend** API called from the notification worker for daily/instant job alert digests.
