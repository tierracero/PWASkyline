# Range calendar correction

Scope approved by the user: shared DateRangeSelection and every PWA consumer, including custom range construction. No server changes. Existing user edits are preserved. Primary checklist: patch_review_skill.md; architecture API-001/API-003 (no wire changes).

Reviewed approach: expose one computed Gregorian Monterrey calendar in DateRangeSelection, use it for extraction and reconstruction of preset components, offer a relativeTo date seam for deterministic checks. Preserve existing period arithmetic and endpoint inclusivity. Patch manual range constructors and input day extraction in the 12 consuming views to use that same calendar. Fiscal official-date issuance and unrelated trip/picker/grouping work remain outside this patch.

Validation: deterministic Today/yesterday and month/year boundaries, all preset cases with preserved ordering, GMT host behavior, native and WASI compilation where available. User's conversation-wide build permission remains active. Review task delta against saved source snapshots; no PWA commit. Publishing shared code only on main if publishing is required to update PWA; current user instruction and existing permission cover necessary package publishing.
