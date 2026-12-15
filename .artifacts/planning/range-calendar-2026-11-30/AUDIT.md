# Range-calendar audit

Implemented shared DateRangeSelection.calendar (Gregorian America/Monterrey, fixed UTC-6 fallback if named zone unavailable). Presets extract all components and construct dates through that one calendar. range(relativeTo:) enables deterministic probes; existing range property remains compatible. Existing period arithmetic/inclusivity is preserved.

Published TCFundamentals main commit 588fd95. Shared package working tree is clean. Native macOS and both Docker dependency paths resolve that commit. No server changes or API writes.

PWA: 12 direct consumer views patched; 24 raw manual constructors and fiscal search helper use the same calendar. Exact task-only replacement audit passed against captured baseline, preserving unrelated user edits. Existing labels already use corrected shared formatters. Fiscal official-date issuance and other trip/picker/grouping issues are outside this patch.

Verification:
- Existing DateDisplayTests: 4 cases passed.
- New DateRangeSelectionTests: 3 test functions passed (3 Today samples, Yesterday across year boundary, all 17 preset cases across 3 samples).
- Source-derived WASI probe compiled with Swift 6.3.3, executed under PWA Wasmer with Calendar.current GMT, passed Today/manual-equivalence/month/year and all preset ordering checks. Initial runner erroneously called a reactor export on a command module after successful checks; runner corrected and rerun exited 0.
- Full PWA App WASI debug compilation succeeded in 90.45 seconds; App.wasm produced.
- Focused changed-source whitespace check passed. Full repository diff check reports pre-existing whitespace in PaymentConfirmationView.swift, untouched by this task.

No PWA commit. No release build, browser verification, or normal SwiftStream DevPublic packaging performed in this task. Compiled App.wasm is in .build/.wasi; the served browser bundle still needs the normal debug packaging/refresh.
