# Quality, Security & Testing Rules

1. Every PR must pass **Code Review**, **Security Review**, **Zero-AI Audit**, and **Testing Verification** before merging into `dev` or `main`.
2. Never approve code that silently triggers an LLM call, hides which BYOK model is running, omits RLS policies on user tables, or logs decrypted secrets.
3. Every bug fix must include a regression test in `pytest` or `vitest`/`playwright`.
