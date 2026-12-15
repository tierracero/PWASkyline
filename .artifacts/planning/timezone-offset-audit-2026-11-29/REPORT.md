# PWASkyline six-hour adjustment audit

## Result

The note-display correction is complete and verified in the running local PWA. Additional manual time adjustments remain outside those display properties. This audit did not modify their production source or send API writes. Complete time-zone recovery requires a separate, coordinated correction of these input/report paths; deleting every six-hour expression would break conversions that currently compensate for the WASI default GMT calendar.

Scanned 2211 PWA/shared-helper source files and 1782 additional source files across 11 other first-party dependencies (3993 total). Generated public output, build artifacts and node_modules were excluded from semantic inventory. No additional matches were found in the other first-party dependencies or source-owned JavaScript/TypeScript/HTML.

Inventory: **79 active (uncommented) timestamp/hour adjustment occurrences**, **2 fixed-zone declarations**, and **1 malformed ISO-offset literal**, across **21 files**. Three additional occurrences in the PWA Date extension are inside a block comment and do not execute. Repeated start/end expressions on the same line are counted separately.

## Verified runtime and reproductions

- Chrome reports America/Monterrey (UTC−6). The matched Swift 6.3.3 WASI SDK reports Foundation/Calendar.current as GMT, while named Monterrey lookup succeeds. Browser detection is not equivalent to changing the Foundation default calendar.
- Trip base-location round trip: an unchanged 08:01 Monterrey selection is prefilled as 14:01 and reserializes **+21,600 seconds**. Its create/update wrappers forward the resulting `uts` directly.
- Trip item-location round trip: an unchanged 08:01 selection reserializes **−21,600 seconds**, because a correctly time-zone-aware parsed instant is manually reduced afterward. Around midnight, mixed day/hour calendars amplify the error: the sample 22:01 round trip produces **+64,800 seconds** (+18 hours).
- Shared Today range: a normal mid-month case returns the correct local midnight, proving its +6 is not always redundant. At 01:01 Monterrey on 1 November 2026, it instead selects **1 October 2026** as the start (31 days early). The source combines a shifted Date with independently zoned day/month components.
- These are pure source-derived WASI probes; no appointment, trip, fiscal document, payment or other server record was modified.

## Prioritized findings

| Area | What happens | Server/data effect | Recommended correction |
|---|---|---|---|
| Trip base and item forms | Base prefill adds six hours; item parsing subtracts six hours after a fixed-zone Gregorian conversion; day/hour components use different zones | Verified changes to `uts`; base create/update APIs and item callback payload carry the shifted result | Use one business-zone calendar for both field prefill and parsing; require unchanged edit → identical epoch |
| Shared DateRangeSelection | Subtracts six hours from now, constructs bounds with Calendar.current and adds six hours to 17 preset ranges | Report/search from/to epochs; reproduced wrong-month boundary | Construct business-day/period boundaries in one explicit calendar, preserving each existing period definition and inclusivity |
| Native calendar picker | Adds six hours after Calendar.current construction | Used by order due-date update, service/rental creation, followups, memberships and social scheduling | Replace implicit GMT compensation with an explicit business-zone calendar; preserve current correct wire instants |
| Fiscal official/search dates | Adds six hours; official date also retains a separate +5-second adjustment | officialDate reaches fiscal create4; custom search reaches fiscal search | Preserve the separate +5-second adjustment pending confirmation of its purpose, and preserve date validation; convert once with an explicit zone, not raw epoch arithmetic |
| Manual report date filters | 12 start/end pairs add six hours in 11 views/files | Request filters for advanced search, order/trip reports, stock/activity/transfers/merma/manual dispersion and sales history | Same explicit calendar conversion as preset ranges; verify existing correct windows are preserved |
| Inventory grouping/CSV and trip print | Six inventory soldAt paths subtract six hours; trip print adds six hours before the corrected display formatter | Can group/export or print the wrong civil day; no API write at those expressions | Group and render original instants with consistent calendar components |
| Login greeting and reminder checks | Login once and reminder scheduler five times subtract six from Date.hour, which already selects Monterrey | Wrong greeting or reminder threshold; not a stored date field | Read the business-zone hour once; preserve reminder interval/frequency rules |
| Shared string/ISO helpers | String getDate subtracts six from an ISO hour and ignores the encoded offset; WASI isoFormat emits +6000 | Shared-library hazards; no direct PWA isoFormat call found, and confirmed fiscal officialDate callers use Int64 | Offset-aware string parsing and valid offset serialization; audit other package consumers before changing contracts |

## What should not be blindly removed

- `TimeZone(secondsFromGMT: -6 * 60 * 60)` defines a zone. It does not itself shift a stored Unix timestamp. The extra arithmetic after constructing a date in that zone is the trip-item bug.
- With Foundation Calendar.current currently GMT, selected local midnight must become 06:00 UTC. Several +6 conversions currently produce that correct instant. Removing the addition without changing calendar construction would move server dates six hours early.
- Calendar days, seven-/fifteen-/thirty-day report durations and reminder frequency intervals are business periods, not automatically time-zone corrections. Their definitions must be preserved.
- Already persisted dates cannot be repaired safely by shifting all historical records; this audit did not change stored data.

## Complete active source inventory

| Source | Lines | Category |
|---|---|---|
| `Sources/App/ViewControlers/WorkViewControler.swift` | 4186, 4194, 4202, 4210, 4218 | timestamp/hour arithmetic |
| `Sources/App/ViewControlers/LoginViewcontroler.swift` | 554 | timestamp/hour arithmetic |
| `Sources/App/Snippits/ProductTransferReportView.swift` | 442, 444 | timestamp/hour arithmetic |
| `Sources/App/Snippits/AdvancesSearchViewControler.swift` | 1762, 1764 | timestamp/hour arithmetic |
| `Sources/App/Snippits/ToolViewHistoricalInventoryManualDispertionsView.swift` | 624, 626, 1823, 2294, 2358 | timestamp/hour arithmetic |
| `Sources/App/Snippits/SelectCalendarDate.swift` | 534 | timestamp/hour arithmetic |
| `Sources/App/Snippits/ToolFiscal/ToolFiscal.swift` | 53, 87 | timestamp/hour arithmetic |
| `Sources/App/Snippits/Tools/HistorySettings/Tools+HistorySettings+OrderProcessing/Tools+HistorySettings+OrderProcessing+Reports.swift` | 414, 416, 1478, 1480 | timestamp/hour arithmetic |
| `Sources/App/Snippits/Tools/HistorySettings/Tools+HistorySettings+TripProcessing/Tools+HistorySettings+TripProcessing+Reports.swift` | 471, 473 | timestamp/hour arithmetic |
| `Sources/App/Snippits/ProductManager/Audit/ProductManager+Audit+Inventory.swift` | 633, 635, 5287, 5807, 5871 | timestamp/hour arithmetic |
| `Sources/App/Snippits/ProductManager/Audit/ProductManager+Audit+Products.swift` | 438, 440 | timestamp/hour arithmetic |
| `Sources/App/Snippits/ProductManager/Audit/ProductManager+Audit+Transfers.swift` | 369, 371 | timestamp/hour arithmetic |
| `Sources/App/Snippits/ProductManager/Audit/ProductManager+Audit+Activity.swift` | 276, 278 | timestamp/hour arithmetic |
| `Sources/App/Snippits/ProductManager/Audit/ProductManager+Audit+Merms.swift` | 308, 310 | timestamp/hour arithmetic |
| `Sources/App/Snippits/SalePoint/SalePoint+HistoryView.swift` | 790, 792 | timestamp/hour arithmetic |
| `Sources/App/Snippits/TripControler/TripControler+ManageLocationBase.swift` | 15, 26, 38 | fixed-zone declaration, timestamp/hour arithmetic |
| `Sources/App/Snippits/TripControler/TripPrintEngine.swift` | 302 | timestamp/hour arithmetic |
| `Sources/App/Snippits/TripControler/TripControler+ManageLocationItem.swift` | 32, 64 | fixed-zone declaration, timestamp/hour arithmetic |
| `TCFundamentals/Sources/TCFundamentals/General/Enums/DateRangeSelection.swift` | 80, 111, 134, 158, 181, 199, 230, 268, 286, 314, 358, 377, 423, 473, 491, 519, 548, 580 | timestamp/hour arithmetic |
| `TCFundamentals/Sources/TCFundamentals/Functions/getDate.swift` | 59 | timestamp/hour arithmetic |
| `TCFundamentals/Sources/TCFundamentals/Extention/Date.swift` | 360 | ISO offset literal |

## Direct server-bound traces

- ManageLocationBase → FiscalLocationBase.uts → custCommercialTrips.createLocation/updateLocation → CreateLocationRequest/UpdateLocationRequest.uts.
- ManageLocationItem → FiscalLocationItem.uts → caller trip/location payload. No automatic post-save normalization was assumed.
- SelectCalendarDate callback → OrderView.setDueDate → custOrderV1.update(uts:); the same picker is reused by service/rental creation, followups, membership dates and social confirmation.
- ToolFiscal officialDate parser → rendered fiscal data → fiscalV1.create4(officialDate:). Search parser/preset range → fiscalV1.search(from:to:).
- Manual/preset report bounds → the existing read/report request from/to or startAt/endAt fields. API wrappers preserve the supplied integer timestamps.

## Evidence and safe remediation order

1. Normalize shared calendar/component extraction, ISO input parsing and date ranges with deterministic month/year/midnight tests.
2. Normalize trip prefill/parsing and the shared calendar picker. Verify unchanged-edit round trips before any API submission.
3. Normalize fiscal/manual report construction while preserving validation, the separate +5 seconds pending confirmation of its purpose, range definitions and end inclusivity.
4. Remove remaining display/grouping/hour compensations once their calendar consumers are consistent.
5. Build/test sequentially, inspect existing records read-only, and validate actual wire payloads without issuing fiscal documents or modifying business data.

Evidence: inventory.json, first-party-dependency-scan.json, trip-probe.log and range-probe.log in this folder. The audit is complete; the additional production-source corrections listed above have not been applied.
