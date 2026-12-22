# Git Workflow, Code Review, Security & CI Standards

This repository enforces **Gitflow-lite** with automated local hooks, GitHub Actions CI/Security gates, and Antigravity review subagents.

---

## 1. Branching Strategy (Never Commit to `main`)

```text
main         (Protected production releases ONLY — zero direct commits ever)
 └── dev     (Protected integration branch — receives reviewed feature PRs)
      ├── feat/<scope>      (New feature work)
      ├── fix/<scope>       (Bug fixes)
      ├── docs/<scope>      (Documentation & Figma PNGs)
      ├── refactor/<scope>  (Non-behavioral refactors)
      ├── test/<scope>      (Test suites)
      ├── chore/<scope>     (Tooling, dependencies, CI)
      └── release/vX.Y.Z    (Release prep branch merged into main via PR)
```

### Strict Rules
1. **Never commit directly to `main`** — enforced in 3 layers:
   - Local Git pre-commit hook (`.githooks/pre-commit`)
   - Antigravity `PreToolUse` hook (`.agents/plugins/git-commit-kit/hooks.json`)
   - GitHub Actions `branch-guard.yml` + GitHub branch protection rules
2. **Conventional Commits required** (enforced by `.githooks/commit-msg` & CI):
   - Format: `<type>(<scope>): <concise imperative summary>`
   - Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`
   - Example: `feat(api): add priority failover cooldown handling in llm_router`
3. **PR Ownership Rule (Agent Creates PRs, Maintainer Merges)**:
   - The AI agent branches off `dev`, makes atomic commits, pushes the branch to `origin`, and opens the Pull Request with a filled checklist.
   - **Only the human repository owner reviews and merges PRs** into `dev` or `main`. The agent never merges PRs automatically.
4. **One logical concern per commit**, aligned with [`docs/COMMIT_PLAN.md`](./COMMIT_PLAN.md) — update commit & PR checkboxes (`[ ]` → `[x]`, `Pending` → `Done`) as milestones complete.

---

## 2. Local Hook Activation

Run once after cloning the repository:

```bash
git config core.hooksPath .githooks
chmod +x .githooks/pre-commit .githooks/commit-msg
```

What the hooks guard:
- `.githooks/pre-commit`: Blocks commits on `main`/`master` and blocks staging `.env`, `.pem`, `.key`, or service-account JSON files.
- `.githooks/commit-msg`: Enforces Conventional Commits syntax.

---

## 3. Automated GitHub Actions Workflows (`.github/workflows/`)

| Workflow | Trigger | What It Verifies |
| :--- | :--- | :--- |
| **`ci.yml`** | PR & push to `dev` / `main` | Frontend (`tsc --noEmit`, ESLint, Vitest, Playwright Zero-AI E2E), Backend (`ruff`, `mypy`, `pytest`). Gracefully skips `apps/web` or `apps/api` until scaffolded. |
| **`security.yml`** | PR & push to `dev` / `main`, weekly schedule | Secret scanning (`gitleaks`), Python SAST (`bandit`), dependency vulnerability audits (`pip-audit`, `npm audit`), and SQL migration RLS checker (`ENABLE ROW LEVEL SECURITY` required on new user tables). |
| **`branch-guard.yml`** | PR to `dev` or `main` | Validates Conventional Commit PR title and blocks any branch other than `dev`, `release/*`, or `hotfix/*` from merging into `main`. |

---

## 4. Mandatory Review & Testing Gates Before Merging Any PR

Every PR into `dev` (and every release PR into `main`) must pass:

1. **Automated CI & Security Checks** (`.github/workflows/ci.yml`, `security.yml`, `branch-guard.yml`).
2. **Code Review** (using `.agents/plugins/quality-security-kit/skills/code-review/SKILL.md` / `code-reviewer` subagent):
   - Architecture & Next.js vs. FastAPI service boundary alignment.
   - Strict TypeScript & Pydantic v2 types (no `any`, canonical schemas).
   - Clean, atomic diffs matching `docs/COMMIT_PLAN.md`.
3. **Security Review** (using `security-review` skill / `security-auditor` subagent):
   - RLS policies present on every user-owned table.
   - No decrypted BYOK keys or OAuth refresh tokens leaked to client or logs.
   - Narrow `drive.file` + `spreadsheets` Google OAuth scopes only.
   - Typst string escaping + SSRF URL validation on external scrapers.
4. **Zero-AI & UI Verification** (using `zero-ai-audit` + `testing-verification` + `theme-a11y-check`):
   - Complete workflow verified with `ai_enabled = false` and zero API keys.
   - Multi-LLM failover tested (`429` → key #2) with visible active-model & "Your Own API" badge.
   - Verified in **Light, Dark, and System** themes using **pure Tailwind CSS** (no UI libraries) against `figma/design/` PNGs.
