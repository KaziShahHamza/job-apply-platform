---
name: commit-workflow
description: >-
  Guides branch creation, atomic staging, verification, Conventional Commit formatting,
  PR creation (leaving merging strictly to the human owner), and COMMIT_PLAN.md checkbox
  tracking while enforcing never committing to main. Use whenever creating branches,
  making commits, or opening pull requests.
---

# Commit-by-Commit & PR Workflow

Follow this procedure for every code, migration, or documentation change:

## 1. Verify Branch Safety (Never `main`)
1. Run `git branch --show-current`.
2. If on `main` or `master`, **stop immediately** and branch off `dev`:
   - `git checkout dev && git pull --ff-only`
   - `git checkout -b <type>/<short-slug>` (e.g., `feat/jd-studio`, `fix/typst-escape`, `docs/figma-designs`).
3. Ensure local git hooks are active: `git config core.hooksPath .githooks`.

## 2. Align with `docs/COMMIT_PLAN.md`
1. Check [`docs/COMMIT_PLAN.md`](../../../../docs/COMMIT_PLAN.md) for the active PR and its atomic commits.
2. Keep each commit focused on **one cohesive logical change**.
3. Update the matching commit checkbox (`[ ]` → `[x]`, `Pending` → `Done`) and PR status (`Pending` → `PR Open`) cleanly.

## 3. Pre-Commit Verification
1. Inspect `git status` and `git diff --staged` (ensure zero `.env`, secret keys, or leftover scratch files are staged).
2. Run the exact verification commands required for the changed layer:
   - Frontend (`apps/web`): `npm run typecheck && npm run lint && npm test`
   - Backend (`apps/api`): `ruff check . && mypy . && pytest`
   - Migrations (`supabase/migrations`): verify `ENABLE ROW LEVEL SECURITY` + policies exist for every new user-owned table.

## 4. Conventional Commit Message
Format: `<type>(<scope>): <concise imperative description>`
- Valid types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`
- Example: `feat(api): add multi-provider BYOK LLM failover router with cooldowns`

## 5. Opening a Pull Request (Never Self-Merge)
1. Push the feature branch: `git push -u origin <branch-name>`.
2. Run `code-review`, `security-review`, and `zero-ai-audit` before opening the PR.
3. Open the PR on GitHub targeting `dev` (or `main` **only** from `dev`, `release/vX.Y.Z`, or `hotfix/*`) with `.github/PULL_REQUEST_TEMPLATE.md` filled out completely.
4. **Stop and hand the PR link to the user.** The repository owner reviews and merges every PR — never call `merge_pull_request`.
