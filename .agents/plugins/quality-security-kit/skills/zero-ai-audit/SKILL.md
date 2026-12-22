---
name: zero-ai-audit
description: >-
  Audits features to verify Zero-AI-First compliance, absence of silent/auto-triggered
  LLM calls, explicit user action buttons, and clear User-API + Active-Model attribution
  banners and badges. Use on every feature PR touching JD Studio, CV Editor, Company Info,
  Market Hub, Jobs Feed, or Prep Hub.
---

# Zero-AI-First & BYOK Attribution Audit

Verify every single item below on the feature under review:

## 1. Works Completely Without AI
- Turn `feature_toggles.ai_enabled = false` and ensure no rows exist in `user_llm_keys`.
- Walk through the entire page/workflow:
  - Does the page render without errors or blocking paywall/key-setup modals?
  - Is there a complete non-AI path (manual editor, free template, instant deterministic score, cached public company intel, curated market data, or zero-AI quiz)?

## 2. Zero Silent / Automatic AI Calls
- Inspect `useEffect`, `onChange`, `onBlur`, `onPaste`, and Server Component loaders:
  - Confirm **zero** calls to `/api/ai/*` or `llm_router` occur without an explicit user button click.
  - On JD paste, confirm ONLY `POST /api/match/instant` (zero-AI) fires.

## 3. Respects Global & Per-Feature Toggles
- Confirm both frontend UI and FastAPI backend check `profiles.feature_toggles.ai_enabled` AND the specific per-feature toggle (e.g., `ai_cv_tailor`, `ai_cover_letter`, `ai_company_research`).

## 4. User-API Reminder & Active Model Visibility
- Confirm every AI panel/drawer clearly states: **this is the user's own API key doing the work (not the app's AI)**.
- Confirm loading states display the **exact active provider & model name** (`Running via YOUR <Provider> API · <model>`).
- Confirm failover states notify the user when switching from a rate-limited key to the next priority key.
- Confirm AI-generated results persist an attribution badge showing which user model generated them.
