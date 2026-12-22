# Deployment, Custom Domain & Low-Cost Scaling Playbook

Because this platform is **Zero-AI-First**, **BYOK (users bring their own LLM API keys)**, and **Own Drive (users store files in their own Google Drive)**, your marginal infrastructure cost per user is close to **\$0**. You do **not** need an expensive \$150+/mo PaaS stack to serve thousands of users.

---

## 1. Stage-by-Stage Infrastructure & Cost Strategy

### Stage 1 — Launch & Beta (0 to ~1,000 Users): **\$0 / month**
Start fast with zero upfront spend while keeping everything Docker-portable:

| Component | Service | Cost | Notes |
| :--- | :--- | :--- | :--- |
| **Frontend (`apps/web`)** | **Vercel Free** (or Cloudflare Pages Free) | \$0 | Automatic previews on PRs, free SSL |
| **Python API (`apps/api`)** | **Render Free** (or Koyeb Free) | \$0 | Docker container (FastAPI + Typst + `python-docx`) |
| **Database & Auth** | **Supabase Free** | \$0 | 500MB Postgres, 50,000 MAUs Auth, Vault, RLS |
| **Queues & Caching** | **Postgres itself** (no Redis service yet) | \$0 | `pg_cron` + shared `companies` (30d) & `job_postings` tables |
| **Email Alerts** | **Resend Free** (3,000/mo) or **Brevo Free** (9,000/mo) | \$0 | Daily batched digests |

---

### Stage 2 — Production & Thousands of Users (1,000 to 20,000+ Users): **\$12 – \$37 / month**

Instead of paying \$20–\$50 per container across 5–6 PaaS services (\$150+/mo), consolidate onto **2–3 services** using a single modern VPS (Hetzner / DigitalOcean / Contabo) running **Docker Compose** or **Coolify** (free, open-source self-hosted Vercel/Render alternative) behind **Cloudflare Free**:

#### Option A — Low-Ops Hybrid (Recommended for 1k–15k users): **~\$12 – \$37 / month**
| Component | Service | Monthly Cost | Why It's Cheap & Fast |
| :--- | :--- | :--- | :--- |
| **DNS, SSL, CDN & WAF** | **Cloudflare Free** | \$0 | Free DDoS protection, edge caching, rate limiting rules |
| **Frontend (`apps/web`)** | **Cloudflare Pages** (Free, unlimited bandwidth) or hosted on the VPS | \$0 | Zero bandwidth overage charges |
| **API + Workers + Local Redis** | **1× Hetzner VPS** (`CAX21` 4 vCPU / 8GB RAM ARM or `CPX31` x86) with **Coolify / Docker** | ~\$7 – \$15 | Runs FastAPI (4 workers), Typst PDF renderer, 7-day job scraper worker, AND local Redis all on one box |
| **Database & Auth** | **Supabase Free** (up to 50k MAUs & 500MB) → **Supabase Pro** when exceeded | \$0 → \$25 | Managed backups, Auth, Vault, Supavisor pooling |
| **Email Alerts** | **AWS SES** (\$0.10 per 1,000 emails) | ~\$1 – \$5 | 50,000 emails costs \$5 (vs \$20–\$50 on PaaS email) |
| **Total** | **3 services total** | **~\$12/mo** (with Supa Free) or **~\$37/mo** (with Supa Pro) | Handles 10,000+ monthly active users smoothly |

#### Option B — Ultra-Lean All-In-One VPS (2 services total): **~\$15 – \$20 / month**
- **Cloudflare Free (\$0)** + **1× Hetzner VPS (~\$15/mo)** running Coolify/Docker (`Next.js` + `FastAPI` + `Worker` + `Redis` + `PostgreSQL/Supabase Self-Hosted`) + **Cloudflare R2** automated encrypted DB backups (~\$0.50/mo) + **AWS SES (~\$2/mo)**.
- Tradeoff: Lowest possible cost, slightly more DevOps responsibility (OS updates & backup monitoring).

---

## 2. How to Cut Over to Your Custom Domain Later (~15 Minutes, Zero Code Changes)

Because every URL is environment-driven (`NEXT_PUBLIC_APP_URL`, `NEXT_PUBLIC_API_URL`, `ALLOWED_ORIGINS`, `GOOGLE_OAUTH_REDIRECT_URI`), moving from `*.vercel.app` / `*.onrender.com` to `yourdomain.com` requires **zero code rewrites**:

1. **Buy Domain** (Cloudflare Registrar / Porkbun / Namecheap — ~\$10/year) and point nameservers to **Cloudflare Free**.
2. **DNS Records**:
   - `yourdomain.com` & `www` → Vercel / Cloudflare Pages / VPS IP.
   - `api.yourdomain.com` → Render / Hetzner VPS IP (with automatic SSL via Render or Caddy/Coolify).
3. **Update Env Vars**:
   - Frontend: `NEXT_PUBLIC_APP_URL=https://yourdomain.com`, `NEXT_PUBLIC_API_URL=https://api.yourdomain.com`
   - Backend: `ALLOWED_ORIGINS=https://yourdomain.com`, `GOOGLE_OAUTH_REDIRECT_URI=https://api.yourdomain.com/api/drive/callback`
4. **Update Auth & OAuth Providers**:
   - **Supabase Auth**: Set Site URL to `https://yourdomain.com` and add `https://yourdomain.com/auth/callback`.
   - **Google Cloud Console**: Add `https://yourdomain.com` (Origin) and `https://api.yourdomain.com/api/drive/callback` (Redirect URI).
5. **Email Authentication**: Add SPF, DKIM, and DMARC records for `yourdomain.com` in Cloudflare so job alerts land in Primary Inbox.

### Google OAuth Verification Checklist (Before Public Launch > 100 Users)
- In Google Cloud Testing mode, OAuth is capped at 100 test users.
- Before opening to the public, publish a **Privacy Policy** and **Terms of Service** on `yourdomain.com` and submit for Google OAuth Verification.
- Because we strictly request **`drive.file`** + **`spreadsheets`** (and **never** full `drive`), Google classifies this as a non-restricted / lower-friction scope — avoiding the expensive CASA Tier-2 security audit!

---

## 3. Architectural Habits Baked Into Phase 1 (Zero-Rewrite Portability)

To move smoothly from **\$0 Free Tier** → **\$12–\$37/mo VPS** → **Multi-Server Scale** without rewriting code:

1. **Docker-First Python API**: `apps/api/Dockerfile` bundles Python 3.12 + static `typst` binary (~30MB), so it runs identically on Render today and Hetzner/Coolify later.
2. **100% Stateless API**: Never store user files or session state on local disk; process uploads/exports in memory or ephemeral `/tmp` cleaned up in `finally` blocks.
3. **Shared Data Caching**:
   - `companies` cached 30 days globally → 5,000 users checking the same company triggers **1** external lookup, not 5,000.
   - `job_postings` & `field_news_items` polled once globally per schedule → shared across all users via indexed Postgres queries + CDN caching.
4. **Rate Limiting & Abuse Guards**: Per-user rate limits on `/api/export/pdf`, `/api/company/intel`, and `/api/ai/*` (using in-process limiter at Stage 1, flipping to local Redis on VPS at Stage 2).
5. **Daily Batched Email Digests**: Default alerts to 1 daily digest per user instead of per-posting emails to keep email volume 10× lower.
