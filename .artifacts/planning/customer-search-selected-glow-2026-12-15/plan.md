# Selected customer blue border/glow

Reviewed scope: the customerSearch selected-option selector in TCCrystalSurfaceTheme.swift and small horizontal glow gutters on SearchCustomerView.resultsList. Docs: UI architecture verified fact and task archive. IDs SWWEB-001/002; no behavior, API, theme root, user row content, palette or generated changes.

The generic crystal .box rule forces a soft border with !important, overriding the row's current state-bound border color. Add a more-specific customerSearch .box[role=option][aria-selected=true] rule that sets border-color to the existing --tc-crystal-blue with matching importance, reinforces its inner edge and draws two soft blue halo layers. Scope specificity keeps the highlight during hover/focus. Reuse the palette variable and established color-mix syntax. Add 7px horizontal padding/border-box to resultsList so halo edges are visible inside the scroller. Existing aria-selected updates already drive all keyboard/focus selection states.

Review selector specificity, current selected-state propagation, inherited/inline styles, scrollbar/layout bounds, scoped diff/whitespace and tracked-file hashes. No tests for this reversible CSS change; no build/compiler/browser validation without separate confirmation.
