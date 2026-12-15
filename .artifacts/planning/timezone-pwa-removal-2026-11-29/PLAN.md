# PWA-only six-hour adjustment removal

User reviewed the audit and explicitly narrowed the scope: change PWASkyline only, remove manual +/- six-hour corrections, do not change the server or packages, and defer other calendar issues to future tests. After being told that some existing +6 values compensate for Foundation's GMT calendar and their removal changes outgoing times, the user explicitly confirmed this narrower patch.

Reviewed implementation:
1. Use the audited inventory to remove only the 43 active timestamp/hour arithmetic occurrences in PWA source (18 files). Preserve fixed TimeZone(secondsFromGMT: -6*60*60) definitions; they define a zone rather than modifying an instant. Leave commented-out legacy code and unrelated day durations/CSS numbers alone.
2. Remove six-hour terms from prefill, picker/report callbacks, inventory grouping, printing, greetings and reminder-hour checks. Preserve the separate fiscal +5 seconds, existing calendar selection, validation, API models/fields and reminder thresholds/intervals. Do not change TCFundamentals DateRangeSelection or other package code.
3. Audit the exact diff and rescan PWA source for equivalent arithmetic. Run focused pure WASI probes on the modified input functions, recording both successful daytime round trips and remaining midnight/current-GMT effects. Do not silently introduce the broader explicit-calendar remediation from the prior proposal.
4. Run a debug app build/normal packaging using the session's existing build authorization. No concurrent debug/release packaging. Verify artifacts and read-only UI where possible. No API writes, server edits, package commits/pushes, PWA commit or historical-data migration.

Owners: SWWEB-001/003 and API-001/002/003. Completion means the requested PWA arithmetic removal is implemented and tested, with remaining shared-package/calendar limitations explicitly reported; it does not mean all prior audit findings are corrected.
