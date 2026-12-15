# Narrow removal validation

The user explicitly confirmed PWA-only removal after the outgoing-time/GMT consequence was explained. The patch removes 43 active arithmetic occurrences in 18 PWA files. It preserves fixed-zone definitions, the separate fiscal +5 seconds, validation, API shapes, reminder thresholds/intervals and all package/server source.

Source rescan: zero active PWA timestamp/hour corrections remain. The only live six-hour expressions define the two unchanged trip time zones. Three 21600 matches remain inside the pre-existing fully commented PWA Date extension; they do not execute.

Pure source-derived WASI probe: daytime trip base/item round trips now preserve the epoch (delta 0); the fiscal second remains 5. Remaining midnight round trips still differ by one day because existing shared day/hour calendar components are inconsistent. A raw fiscal custom-range boundary is 21600 seconds earlier than explicit Monterrey midnight with Calendar.current GMT. The unchanged shared DateRangeSelection month-boundary issue remains. These are recorded limitations of the user-selected narrow removal, not claimed fixed or silently compensated.

No API requests or server record changes were performed. Normal debug packaging passed in 1m29s. Independent validation passed for App/Service WASM, matching gzip/Brotli content and required HTML/JS/manifest files. git diff --check passed. Package trees remain clean; PWA source changes are uncommitted. No release build or production deployment was performed.
