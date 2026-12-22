---
name: security-review
description: >-
  Conducts a security audit covering Supabase RLS policies, Vault BYOK key handling,
  Google Drive narrow OAuth scopes, Typst/DOCX injection prevention, SSRF protection
  on external scrapers, and secret leakage. Use on every auth, database, AI, export,
  Drive, or scraper change.
---

# Security Review Checklist

Inspect changed files and git diffs against every security domain below:

## 1. Supabase Postgres & RLS
- Every new user-owned table enables `ROW LEVEL SECURITY` in the same migration.
- `USING (auth.uid() = user_id)` and `WITH CHECK (auth.uid() = user_id)` are present on all user-owned tables.
- Shared tables (`companies`, `regional_platforms`, `top_companies_directory`, `role_tools_skills`, `field_outlooks`, `field_news_items`, `job_postings`, `prep_questions`) restrict writes strictly to `service_role`.
- FastAPI verifies Supabase JWT signature & expiration on every protected endpoint before querying on behalf of a user.

## 2. BYOK LLM Keys & Google OAuth Secrets
- API keys and Google refresh tokens are stored exclusively in **Supabase Vault** (`vault_secret_id`), never in plaintext columns or client storage.
- No API endpoint returns raw secrets; only `key_hint` (last 4 chars) is returned.
- FastAPI logs, exception handlers, and `llm_failover_logs` never log raw keys, bearer tokens, or Authorization headers.

## 3. Google Drive Privacy ("Own Drive")
- OAuth scopes are strictly limited to `https://www.googleapis.com/auth/drive.file` and `https://www.googleapis.com/auth/spreadsheets` (never full `drive`).
- Uploaded user CVs/photos are processed in memory or ephemeral `/tmp` and deleted immediately (`try/finally`).

## 4. Document Engine Injection (Typst & DOCX)
- Every user-supplied CV field is properly escaped before interpolation into `.typ` templates.
- Typst compilation runs with `--root` restricted to the read-only templates directory and explicit execution timeouts.

## 5. External HTTP & SSRF Guards (Company Intel & Job Fetcher)
- Any user-supplied URL (job URL, company website, custom career page) is validated to allow only `http`/`https` schemes and block loopback (`127.0.0.0/8`, `::1`), RFC1918 private IPs (`10/8`, `172.16/12`, `192.168/16`), and cloud metadata IPs (`169.254.169.254`).
- All `httpx` requests enforce timeouts and max response byte limits.

## 6. Automated Security Scans
- Verify `bandit -r apps/api` (if present), `pip-audit`, `npm audit --audit-level=high`, and `gitleaks` report zero unresolved high/critical findings.
