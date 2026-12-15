# Whole-PWA six-hour adjustment audit

User asks to locate manual plus/minus six-hour adjustments throughout PWASkyline, including dates sent to the server. This is an audit scope; do not blindly delete offsets or change server records.

Reviewed approach:
1. Scan source-owned Swift/JS/TS (exclude generated public output, dependency/build caches and node_modules), plus the authoritative local TCFundamentals date helpers used by the PWA. Include 21600, 6*60*60 permutations, hour -/+ 6, UTC-offset literals and equivalent millisecond forms. Distinguish active code, comments, fixed-zone definitions and actual timestamp arithmetic.
2. Trace every active arithmetic group to its consumers and API request fields. Classify display, native input prefill, wall-clock-to-epoch parsing, report ranges and exports.
3. Reproduce risky round trips and boundary cases using the matching WASI SDK, with pure source-derived fixtures and no API writes. In particular check trip creation/editing, fiscal date boundaries and shared DateRangeSelection. Preserve business range definitions during audit.
4. Deliver a complete inventory with verified impacts, false positives/legitimate conversions, and a focused remediation plan. Additional source fixes must have their own reviewed scope and validation; no blanket offset removal.

Owners: SWWEB-001/003 and API-001/002/003. Shared models/date logic remain in TCFundamentals. Prior formatter fix is published as 9244a9e, resolved in both build paths, debug packaging passed in 1m54s, and live note display is verified as Dom 29/Nov 26 22:01. Final debug artifacts passed independent verification.
