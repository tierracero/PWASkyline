# Glow audit

- The existing crystal .box border-color is important; the selected rule uses matching importance and higher specificity under customerSearch only. Its role=option and aria-selected=true constraints match the row attributes and current highlight-update path.
- The selected rule is more specific than normal box/interactive hover/focus/active shadow selectors. Nonselected cards and other theme variants retain their existing rules.
- All glow colors derive from the existing --tc-crystal-blue variable; no new palette is introduced. color-mix syntax already exists in the shared themes.
- One inset rim plus two 8px/16px halo layers emphasize the existing border without changing dimensions. 7px side gutters expose glow inside the local scroller while border-box retains its height. Existing 7px row margins provide vertical spacing.
- Task-relative source diff and whitespace reviewed; only intended tracked paths changed unless listed below. User row and navigation edits preserved.
- No builds, compiler checks, tests or live browser validation were run. No staging/commit.

No unrelated tracked hashes changed.
