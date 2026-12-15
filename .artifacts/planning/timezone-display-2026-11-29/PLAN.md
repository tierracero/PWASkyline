# Time-zone display correction

Browser console verification on localhost:7701/work reports America/Monterrey, offsetMinutes 360. The user confirms a note displayed as 16:01 should show 22:01. This verifies the JavaScript realm, not Foundation's current zone or named-zone support.

Source: TCFundamentals Date.time/formatedShort/formatedLong reconstruct wall-clock components with a different calendar, or subtract 21,600 seconds when the named zone cannot be created. Order appointment and note labels use these shared properties.

Reviewed plan:
1. Run a small probe with the app's actual Swift 6.3.3 WASI SDK and Wasmer host to inspect Foundation current/calendar zones, offsets, named lookup and unshifted date components. Avoid inferring Foundation behavior from JavaScript alone.
2. Correct the shared display helpers in the clean local TCFundamentals source checkout. Select one appropriate display calendar and derive components from the original Date; never modify the instant or mix calendar reconstruction. Choose the WASI fallback from verified probe evidence. Preserve labels, 24-hour format and stored Unix timestamps.
3. Test the reported 22:01 case, midnight/month/year crossings and native/WASI consistency. No order/fiscal/API logic changes. Do not patch .build dependency checkouts.
4. Audit the patch and dependency delivery. Commit/push permission previously covers web only; prepare and test the TCFundamentals correction before requesting any additional publication approval if required. No PWA commit.

PWA ownership: SWWEB-001/003 for display; PLATFORM native/browser boundary. Current PWA Package.swift has an unrelated stray `he` after the web URL that prevents manifest evaluation; preserve other user edits and only address it if needed for the authorized validation.

Probe evidence: matching Swift 6.3.3 WASI + Wasmer reports Foundation current/calendar GMT, while TimeZone(identifier: America/Monterrey) succeeds. For epoch 1796011260, UTC components are Nov 30 04:01, Monterrey should be Nov 29 22:01. The successful old branch constructs Monterrey hour components using Calendar.current (GMT), then Date.hour converts again. Correct all three display properties to extract directly from the original instant with one Monterrey calendar, falling back to the current calendar only when named-zone lookup is unavailable. No timestamp subtraction and no wall-clock reconstruction. Verify the old branch reproduces 16:01 before accepting the correction.
