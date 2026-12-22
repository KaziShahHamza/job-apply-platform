---
name: code-review
description: >-
  Performs structured code review on branch diffs, checking architecture boundaries
  (Next.js vs FastAPI), TypeScript/Pydantic type safety, multi-LLM failover correctness,
  maintainability, and commit hygiene. Use before merging any PR or completing a milestone.
---

# Code Review Procedure

## 1. Gather Context
- Run `git diff dev...HEAD` (or `git diff` for unstaged work) to inspect all changed files.
- Cross-check changes against [`AGENTS.md`](../../../../AGENTS.md) and [`docs/ARCHITECTURE.md`](../../../../docs/ARCHITECTURE.md).

## 2. Review Checklist
1. **Service Boundaries**:
   - No heavy PDF/DOCX rendering, scraping, or LiteLLM calls placed inside Next.js API routes (belongs in `apps/api`).
   - Simple user-owned CRUD uses Supabase RLS cleanly without duplicating backend boilerplate.
2. **Type Safety & Schemas**:
   - Zero `any` types in TypeScript (`apps/web`); Zod schemas stay in sync with FastAPI Pydantic v2 models (`apps/api`).
   - Error handling uses typed error responses and never swallows exceptions silently.
3. **Multi-LLM Failover Quality**:
   - Failover catches `429`, `402`, and `5xx` errors, updates `cooldown_until`, skips cooled-down keys, and returns standardized `ai_meta` (`is_user_api: true`, `provider`, `model`, `failover_events[]`).
   - Non-retriable errors (e.g., `401 Invalid API Key`) mark `last_error_code` clearly and move to the next key without burning retries on the invalid key.
4. **Code Clarity & Scope**:
   - Route handlers are thin; business logic lives in `apps/api/services/*`.
   - Diff is atomic and matches the active item in `docs/COMMIT_PLAN.md`.

## 3. Output Format
Report findings grouped by severity:
- **Blocker** (must fix before merge)
- **Major** (should fix before merge)
- **Minor / Nit** (optional polish)
Include exact clickable `file://` links with line numbers and concrete fixes for every finding.
