# Git & Commit Safety Rules

1. **NEVER commit directly to `main` (or `master`).** Always verify `git branch --show-current` before staging or committing.
2. **Follow Gitflow-lite**: Branch `feat/*`, `fix/*`, `docs/*`, `refactor/*`, `test/*`, or `chore/*` off `dev`, and open PRs into `dev`. Only `dev`, `release/*`, or `hotfix/*` target `main` via PR.
3. **PR Ownership Rule**: The agent pushes branches and **creates Pull Requests**; **ONLY the human repository owner merges PRs.** Never call `merge_pull_request`.
4. **Atomic Conventional Commits & Plan Tracking**: Align every commit and PR with `docs/COMMIT_PLAN.md` using `<type>(<scope>): <imperative summary>`, and update checkboxes (`[ ]` → `[x]`, `Pending` → `PR Open` / `Done`).
5. **Never commit secrets**: Never stage `.env*`, API keys, OAuth client secrets, private keys, or service-account JSON files.
6. **Verify before committing**: Run the verification command listed in `docs/COMMIT_PLAN.md` before every `git commit`.
