## Summary
<!-- Describe what this PR changes and reference the matching step in docs/COMMIT_PLAN.md -->

- Commit plan reference: `docs/COMMIT_PLAN.md` item `#...`
- Branch target: `dev` (or `main` ONLY for `dev` / `release/*` / `hotfix/*`)

---

## Mandatory Quality & Architecture Checklist

### 1. Zero-AI-First & Explicit User Control
- [ ] Tested end-to-end with `ai_enabled = false` and **zero** BYOK API keys stored.
- [ ] Zero silent/auto-triggered LLM calls on page load, JD paste, or form blur.
- [ ] Every AI feature is behind an explicit button and respects `profiles.feature_toggles`.

### 2. Multi-LLM Failover & User-API Attribution *(if touching AI)*
- [ ] Rate-limit (`429`) / quota (`402`) / `5xx` failover to the next priority key is tested.
- [ ] UI visibly reminds the user it is **their own API key (not the app's AI)** and displays the **exact active provider & model name** while running and on results.

### 3. Security & Privacy
- [ ] Every new user-owned Postgres table enables **Row-Level Security (RLS)** with `auth.uid() = user_id`.
- [ ] No decrypted BYOK keys, OAuth refresh tokens, or secrets returned to client or logged.
- [ ] Google OAuth uses narrow `drive.file` + `spreadsheets` scopes only.
- [ ] Typst template inputs escaped / external URLs SSRF-validated *(if applicable)*.

### 4. UI, Pure Tailwind CSS, Themes & Figma Alignment *(if touching `apps/web`)*
- [ ] Built with **pure Tailwind CSS** only (zero third-party UI component libraries).
- [ ] Checked against matching PNG designs in `figma/design/` *(if present)*.
- [ ] Verified in **Light**, **Dark**, and **System** modes with WCAG AA contrast and no theme flash.

### 5. Automated Verification
- [ ] Backend: `ruff check .`, `mypy .`, `pytest`, `bandit` pass.
- [ ] Frontend: `tsc --noEmit`, `npm run lint`, `npm test`, `npm run build` pass.
- [ ] Reviewed via `code-review`, `security-review`, and `zero-ai-audit` skills/subagents.
