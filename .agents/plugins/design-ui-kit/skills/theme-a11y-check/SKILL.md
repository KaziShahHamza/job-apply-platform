---
name: theme-a11y-check
description: >-
  Audits Next.js pages for Light, Dark, and System theme completeness, zero theme flash,
  WCAG AA color contrast, keyboard navigation, and mobile responsiveness. Use before
  merging any UI PR.
---

# Theme & Accessibility Audit Checklist

1. **Dark / Light / System Modes**:
   - Confirm switching `Light` ↔ `Dark` ↔ `System` updates every card, input, modal, badge, table, Kanban column, and chart cleanly.
   - Check for stray hardcoded `bg-white`, `text-black`, or raw hex classes (except intentionally isolated printable CV paper preview).
   - Confirm zero hydration warnings or Flash of Unstyled Theme on page reload.
2. **Contrast & Readability**:
   - Verify text and badge contrast (`>= 4.5:1` body, `>= 3:1` UI/icons) in both Light and Dark themes, especially for green matched-skill chips, amber missing-skill chips, and violet BYOK AI badges.
3. **Keyboard & Screen Readers**:
   - Verify all buttons, dropdowns, theme toggles, Kanban actions, and quiz MCQ options are keyboard-focusable with visible `focus-visible` rings and proper `aria-label`s.
4. **Responsive Layout**:
   - Confirm no horizontal overflow at `390px`, `768px`, `1280px`, and `1440px`.
