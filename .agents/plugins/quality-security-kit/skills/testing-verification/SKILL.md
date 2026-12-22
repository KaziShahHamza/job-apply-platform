---
name: testing-verification
description: >-
  Runs and verifies all backend pytest tests, frontend Vitest unit tests, Playwright
  Zero-AI end-to-end tests, linters, and typechecks before committing or releasing.
  Use whenever verifying a feature, fix, or release branch.
---

# Testing & Verification Runbook

Run the applicable test suites based on which directories exist and changed:

## 1. Backend (`apps/api`)
```bash
cd apps/api
ruff check .
mypy .
pytest -v --cov=.
```
Mandatory coverage areas:
- Zero-AI JD matcher (`< 200ms` deterministic score, matched/missing skills, eligibility flags).
- Multi-LLM failover router (mocked `429` rate limit → cooldown → fallback to key #2 → accurate `ai_meta` & `failover_events`).
- Typst PDF (`%PDF` header) & `python-docx` export validity + Typst special-character escaping.
- Company Intel 30-day cache hit/miss & SSRF private-IP rejection.

## 2. Frontend (`apps/web`)
```bash
cd apps/web
npm run typecheck
npm run lint
npm test
npm run build
```

## 3. Zero-AI End-to-End Smoke Test (Playwright)
```bash
cd apps/web
npx playwright test e2e/zero-ai-flow.spec.ts
```
Confirm the full user flow passes with `ai_enabled = false` and **zero** BYOK keys stored:
- Login → Edit Master CV → Paste JD → Instant Match Score → Fetch Company Info → Manual CV Edit & PDF/DOCX Export → Save to Application Tracker → Switch Light / Dark / System themes.

## 4. Report Results
Summarize exact commands executed, pass/fail counts, and any skipped tests with reasons. Never claim tests passed without running them.
