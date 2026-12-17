# Tasks Archive

## UI-SERVICE-ORDER-TIERRA-CERO — Shared layout and dark crystal form

- Migrated `StartServiceOrder` to shared TierraCero modal, title, grid, cards and action buttons. The task authorization view supplies the visual reference for the single backdrop, navy glass, graphite header and cyan accents. Existing close confirmation, keyboard close ID, form callbacks and rewards design are preserved. IDs SWWEB-001/002/003.
- Reviewed the moved field blocks, close and submit wiring, scoped theme, whitespace and Git status. Build and live browser verification remain pending.

## UI-SERVICE-ORDER-REWARDS — Compact rewards header button

- 2026-12-15. Replaced the rewards block in `StartServiceOrder` with the approved right-aligned blue and gold header button and transparent Level Up star. The existing rewards configuration controls visibility, and the current card state switches the button from the existing activation flow to the disabled 0 Puntos label. IDs SWWEB-001/002/003 and PWA-001/002/003.
- Reviewed the source diff, card enrollment paths and source asset packaging. The PNG has an alpha channel. Build, tests and live rendering remain unverified.

## UI-CUSTOMER-SEARCH-CREATE-001 — Discreet create-account title action

- 2026-12-15. Resolved the `SearchCustomerView` title-bar TODO with a small “Crear Cuenta” button using the existing secondary styling, 13px text and 80% opacity. It forwards the trimmed current search term with an empty account array through `completeSearch`, reusing all callers' established creation flow and one-shot completion protection. IDs SWWEB-001/002/003.
- Reviewed the VHeader action layout, empty-array caller contracts, current-term forwarding, late-response guard, focused diff/whitespace and baseline preservation. The existing no-result action and user-owned Table.swift changes remain untouched. Builds/tests and live browser validation were not run; no staging or commit. Evidence: `.artifacts/planning/customer-search-create-button-2026-12-15/`.

## UI-CUSTOMER-SEARCH-GLOW-001 — Blue selected-result border and halo

- 2026-12-15. Added a customerSearch-only crystal selector for `.tc-v-box[role="option"][aria-selected="true"]` to override the generic important border color with the existing crystal-blue palette, reinforce the inner edge and add two soft outer glow layers. Higher specificity preserves the selection halo during hover/focus without changing normal cards. Added 7px horizontal result-panel gutters so side glow remains visible inside the scroller. IDs SWWEB-001/002.
- Existing keyboard/focus-selected ARIA state drives the rule; selection behavior and user row markup remain unchanged. Reviewed palette reuse, cascade specificity, clipping/layout bounds, focused diff/whitespace and tracked-file preservation. Builds/tests and live browser rendering were not run; no staging or commit. Evidence: `.artifacts/planning/customer-search-selected-glow-2026-12-15/`.

## UI-CUSTOMER-SEARCH-KEYBOARD-001 — Arrow navigation and Enter selection

- 2026-12-15. `SearchCustomerView` highlights its first result, handles input/card ↑/↓ through clamped account-ID navigation, and keeps the active row visible by adjusting only the result panel's scroll position. Input Enter/NumpadEnter selects the active account; without matches it retains manual search. Focused cards retain Enter/Space and clicking. Replaced keyup submission with keydown handling, suppressing default key behavior, IME composition and repeated Enter. Existing user row layout/colors remain for unselected items; selection uses the shared blue accent and explicit RGB `#252c3b` surface. IDs SWWEB-001/002/003.
- Per-view combobox/listbox/option IDs and active/selected attributes track the highlight. Result replacement clears old row references and resets selection; teardown removes highlight listeners/references. Existing validation, request/loading flow, one-shot callback and manual Buscar behavior are preserved. Keyboard/style/DOM APIs, empty/boundary/reset/action paths, focused source/diff and preservation checks reviewed. No builds/tests/compiler or live browser validation ran; no staging or commit. Evidence: `.artifacts/planning/customer-search-keyboard-2026-12-15/`.

## UI-CUSTOMER-SEARCH-RESULTS-001 — Render and select account matches

- 2026-12-15. Replaced empty account rows in `SearchCustomerView.swift` with reusable `VBox(.interactive)` cards for business/personal name, folio, mobile and email. Corrected inverted result-list visibility and retained the 200px scroll area. Click or focused Enter/Space selects one account through the existing callback; manual Buscar retains its full-array behavior. One-shot completion prevents competing selections/manual replies from notifying twice. IDs SWWEB-001/002/003.
- Typing clears obsolete cards; delayed requests/responses compare to the current normalized term and mounted/completed state. Existing `.isLoading` counts finish before stale-response rejection. Teardown invalidates completion and removes account listeners. Shared fields, all three caller contracts, state/list rendering, loading/selection paths, focused diff and preservation checks reviewed. Builds/tests and live browser validation were not run; no staging or commit. Evidence: `.artifacts/planning/customer-search-results-2026-12-15/`.

## UI-CUSTOMER-SEARCH-LOADING-001 — Input loading indicator

- 2026-12-15. `SearchCustomerView.seachCustomerField` applies the existing `.isLoading` class immediately before both typing-triggered and manual account requests. A private pending-request count removes it only after all overlapping callbacks complete; teardown resets the count and class. Validation, debounce, callbacks, search results and the existing manual loading overlay are unchanged. IDs SWWEB-001/002/003.
- Reviewed both request/completion paths, API callback error coverage, teardown, focused source/diff, whitespace and preservation checks. No builds/tests or browser validation run; no staging or commit. Evidence: `.artifacts/planning/customer-search-loading-2026-12-15/`.

## UI-CUSTOMER-SEARCH-HINT-001 — Keyboard navigation placeholder

- 2026-12-15. Replaced the empty results placeholder in `SearchCustomerView.swift` with “Buscar cliente, usa flechas ⬆️ ⬇️ y ENTER para navegar”, using the arrow-icon style supplied by the user. Reuses the existing centered `Table.noResult(label:)` presentation and preserves user search/layout changes. IDs SWWEB-001/002. This is a presentation hint only; keyboard/search behavior is unchanged.
- Focused source/diff, whitespace and preservation checks reviewed. Builds/tests and live browser rendering were not run; no staging or commit. Evidence: `.artifacts/planning/customer-search-hint-2026-12-15/`.

## UI-U-BUTTON-ICON-001 — Chainable icons on large and small buttons

- 2026-12-15. Added `.icon(_ image: Img) -> Self` to `ULargeButton` and `USmallButton` in `UButtons.swift`, using one fileprivate helper. A marked icon replaces its predecessor, keeps an explicit inline height or defaults to `1em`, and displays before the title. The WASM helper retains/seeds the first text node so Web title/state updates preserve the icon. Existing constructors, theme colors/classes and consumers are unchanged. IDs SWWEB-001/002/003.
- Compile correction: the user-supplied build log shows successful native App/Service builds, followed by WASM failures for ambiguous `firstChild`/`ownerDocument` dynamic members and untyped `.null`. Added an explicit JavaScriptKit import, `JSValue` annotations on both property locals, and `JSValue.null`. Checked the installed overload declarations and focused correction diff; no rebuild/tests were run, so corrected WASM compilation remains unverified.
- Reviewed installed Web title/DOM lifecycle behavior, focused source/diff and whitespace checks. A concurrent change to `SearchCustomerView.swift` was detected during the final hash audit and left untouched. No new tests for this reversible UI helper. Builds/tests were not run because this task has no separate authorization under AGENTS.md; live browser rendering remains unverified. No staging or commit. Evidence: `.artifacts/planning/u-button-icons-2026-12-15/`.

Verified completed tasks live here.

## FISCAL-PDF-DOWNLOAD — Fetch issued fiscal PDFs through SkylineServer

- Switched the five active issued-document PDF actions to a shared authenticated GET and removed an obsolete commented-out POS download. The selected invoice supplies its record UUID. XML actions and draft previews retain their own contracts. Architecture IDs API-001, API-002, API-003, and SEC-001.
- Source and diff reviewed. Build and browser verification require separate user confirmation.

## MEDIA-UPLOAD-RETRY-001 — Retry failed asset/trip attachments

- **Completed**: 2026-10-26 (source implementation and isolated checks).
- **Approved scope**: user requests retry buttons for asset-item creation/trip media in all three apps; prior explicit focused build/test authorization applies. Architecture: SWWEB-001/002/003, API-001/002.
- **Implementation**: Local asset upload previews/Files survive failure with retry; feature-owned bounded processing checks resume acknowledged events. Trip rows retain failure/source state, offer retry/discard and block whole-trip/delivery confirmation on pending/failed images. Fresh raw attempts replace only failed events, preserve order, retain successful files and ignore obsolete HTTP/WS/poll callbacks. Remote retry requests another handset capture and keeps the failed placeholder until replacement begins. Repare and native companions implement matching local retry/processing behavior with their own existing API/UI conventions.
- **Verification**: 11 exact-uploader fault scenarios and 14 extracted native/Web state scenarios pass with isolated doubles; all nine changed Swift sources parse. Native sources compile but linking stops on existing duplicate _main. Focused PWA cached-module typechecks stop on Swift 6.2.3 dependencies under the Swift 6.4 compiler; full WASM/browser/live-network behavior remains unverified. Diff/baseline/index/whitespace audit and owner docs/memory are synchronized. No generated output, dependency pin, backend/schema change, deployment, staging or commit command issued.
- **Evidence**: `/Users/victorcantu/Development/apps/version3/.artifacts/media-upload-retry-20261026/` contains the scoped plan, baselines, exact source fixture scope/results, native/PWA logs and final audit.


## ASSET-INVENTORY-FILTER-001 — Cross-client inventory categories

- **Approval**: October 25, 2026; user requests matching iOS/Skyline/Repare filters, confirms the combined active/available category, actual trip/order UUIDs, additional response data as needed, Repare /assets inventory and focused builds/tests.
- **Completed**: October 26, 2026 (source implementation/audit; integrated build unavailable).
- **Scope**: Adds the normal themed USelectField next to inventory search and passes its state into the existing scheduled list controller. Same exclusive buckets/All fallback as native/Repare; actual shared optional reservation IDs, physical custody and current status drive presentation. Existing user form/row/data behavior is preserved.
- **Verification**: Seven touched Swift sources parse; identical actual helper/DTO fixtures pass 16 category cases, 16 payload cases, physical custody/ownership and old/null/new JSON compatibility. Temporary Skyline App build stops on unavailable TCFundamentals revision 417160b; Repare local-source attempt stops on unavailable TaecelAPICore revision 0810e16. Native sources compile with the new shared payload but linking fails on duplicate _main in AppDelegate.o/UIKitPlus.o. Original manifests/pins and generated outputs are preserved. Browser/runtime and live API validation remain unrun; no complete build is claimed.
- **Evidence**: `/Users/victorcantu/Development/apps/version3/.artifacts/asset-inventory-categories-20261025/`. GUI/API/source/memory facts synchronized. Release the updated shared payload/server projection with the clients; no deployment or commit.

---


## ASSET-ORDER-PICKUP-REQUIRED-001 — Mandatory pickup for asset orders (2026-10-24)

- Scope: SkylineServer asset service and Finalize/Cancel/turnout, pickup-status and generic-status handlers; PWASkyline FinalizeConfirmView, CancelationConfirmView, OrderView submission and equipment pickup controls. Architecture: API-002, API-003, DATA-002, SEC-003; PWA API-001, API-002, SWWEB-003.
- Implemented: asset-containing close requests must include each saved equipment/rental ID exactly once and deliver every line before close writes. Asset settlement checks saved delivery. Closed asset orders reject pickup recovery; generic terminal changes use dedicated Finalize/Cancel. Legacy turnout uses the same completeness validation. The PWA offers explicit all-delivered confirmation, retains complete arrays and guards submission/recovery. Existing session connections, ordinary orders, repaired/canceled outcomes and unrelated work are preserved.
- Validation: focused before/after source and shared-contract review, whitespace checks and git-status audit passed; unrelated baseline files remain byte-for-byte unchanged. Evidence: /private/tmp/asset-order-mandatory-pickup-y0i365sf/audit.txt. No build, compiler invocation, tests or browser/runtime validation ran; compiler/runtime behavior remains unverified. No commit created.

## ASSET-ITEM-MAP-BRIDGE-001 — Bundle the asset map factory with its caller

- **Completed**: 2026-10-23 (source fix).
- **Scope/IDs**: AssetItemView, new AssetItemMapBridge, source main.js and affected docs; `SWWEB-001/002/003`, `PWA-001/002/003`.
- **Reviewed cause/plan**: The supplied asAu-5171 payload/CSV has valid coordinates and the live container has nonzero dimensions. Direct HTTP inspection found no createAssetItemLocationMap in deployed main.js, even with a fresh query key. Bundle the existing controller with App/WASM so its factory and Swift caller are delivered together.
- **Implementation**: The mounted view installs the constant bridge script when absent before token/factory lookup. The unchanged controller moved from source main.js into `CustAssets+AssetItemMapBridge.swift`, preserving current marker, gray history/transparency, 4px orange line, unique-location selection and cleanup.
- **Verification**: Supplied data/live DOM/public resource inspection, unchanged bridge extraction, framework Script/append behavior, JavaScript syntax and task-relative diff/whitespace/status reviewed. Builds/tests and corrected live map rendering were not run; no production deployment or public-output edits. Evidence: `.artifacts/planning/asset-item-map-bridge-20261023/`.

---

## MANAGE-POC-CAMERA-PROCESSING-001 — Finish the processed remote photo

- **Completed**: 2026-10-23 (source fix).
- **Scope/IDs**: `ManagePOC` camera/upload completion and processing handlers, affected docs; `SWWEB-001/002/003`, `WS-001/002`.
- **Reviewed plan/cause**: Supplied events show an initial 0x0 camera completion, processing messages, and a later completion with valid image dimensions for the same UUID. The first completion prematurely closed the capture; later processing rewrote the label and the actual final completion was ignored.
- **Implementation**: Keep zero-dimension image completion pending. Publish final metadata/readiness only for a processed image; apply equivalent terminal/readiness checks to the registered remote async upload path, and ignore later processing for finished/cancelled/removed capture IDs. Local upload behavior and existing user edits remain intact.
- **Verification**: Supplied event ordering, shared payload fields, focused source/event-flow and task-relative diff/whitespace/status reviewed. Builds/tests/live camera uploads were not authorized or run. Redacted evidence: `.artifacts/planning/manage-poc-camera-processing-20261023/`.

---

## MANAGE-POC-CAMERA-MOUNT-001 — Restore continuous camera event reception

- **Completed**: 2026-10-23 (source fix).
- **Scope/IDs**: `ManagePOC.didAddToDOM`, affected docs; `SWWEB-001/002`, `WS-001/002`.
- **Reviewed plan/cause**: Existing multi-shot camera request and selected/initiate handlers already allocate one card per event UUID. The missing superclass mount call left `isInDOM` false, causing both the listener and card factory to reject camera events.
- **Implementation**: Call `super.didAddToDOM()` before the existing new-product brand loading. Existing product-camera event routing, duplicate/terminal guards, local upload/edit/avatar/save behavior and the asset-item reference are preserved.
- **Verification**: Framework mount/unmount and event guard paths, focused task-relative diff, whitespace and status reviewed. Builds/tests/live camera uploads were not authorized or run. Evidence: `.artifacts/planning/manage-poc-camera-mount-20261023/`.

---

## ASSET-LOCATION-HISTORY-STYLE-001 — Strengthen history marker and route styling

- **Completed**: 2026-10-22 (source styling).
- **Scope/IDs**: `createAssetItemLocationMap` in `Sources/Service/skyline/js/main.js`, affected docs; `PWA-001/002/003`, `SWWEB-001/002`.
- **Reviewed plan/implementation**: Apply black text and a 3px solid black border to the gray history markers; change the connecting line from 2px gray to 4px orange. Existing opacity-by-age, current marker, history data and map lifecycle are preserved.
- **Verification**: Focused source/diff, JavaScript syntax and whitespace/status audit. Builds/tests/live map rendering were not run; public outputs require normal resource refresh. Evidence: `.artifacts/planning/asset-location-history-style-20261022/`.

---

## ASSET-KARDEX-MAP-HISTORY-001 — Show ten unique asset locations

- **Completed**: 2026-10-22 (source implementation).
- **Scope/IDs**: `AssetItemView`, source-owned MapKit helper, affected docs; `SWWEB-001/002/003`, `PWA-001/002/003`.
- **Reviewed plan**: User confirmed ten total locations including current. Scan every ascending Kardex page, keeping nine newest distinct valid coordinates excluding current and sharing the first page with the event cards. Preserve the current marker; add gray history fading from 50% to 90% opacity and a chronological light gray line. Guard late callbacks and own/destroy the map.
- **Implementation**: Completed history is applied whether map initialization or the page scan finishes first. Failed scans leave current visible and retry from the tabs; missing/invalid coordinates are skipped. Resource paths, generated outputs, note rows, event cards and the standalone map modal are retained.
- **Verification**: API/server ordering, source flow, JavaScript syntax, task-relative diff/whitespace/status reviewed. Builds/tests/browser execution were not authorized or run; normal build/resource refresh remains required. Evidence: `.artifacts/planning/asset-kardex-map-history-20261022/`.

---

## ASSET-ACCOUNT-NOTES-001 — Match asset notes to account note rows

- **Completed**: 2026-10-22 (source implementation).
- **Scope/IDs**: `QuickMessageObject`, `AssetView`, `AssetItemView`, affected docs; `SWWEB-001`, `SWWEB-002`, `SWWEB-003`.
- **Reviewed plan**: Reuse the account note presentation for full asset notes; keep the display field mapping intact, disable priority actions for the read-only asset lists, render newest-first rows with metadata, alternating backgrounds and wrapped messages, and compact the note count/list containers.
- **Verification**: Shared-model field mapping, every existing QuickMessageObject caller/default, both asset render and empty-state paths, and task-relative diff/whitespace/status reviewed. Builds/tests/live rendering were not run under the repository confirmation rule. Evidence: `.artifacts/planning/asset-account-notes-20261022/`.

---

## ASSET-KARDEX-MAP-001 — Open event coordinates in a map modal

- **Completed**: 2026-10-22 (source implementation).
- **Scope/IDs**: `AssetItemView.kardexEventView`, new `Snippits/MapView.swift`, affected documentation; `SWWEB-001`, `SWWEB-002`, `SWWEB-003`.
- **Reviewed plan**: Replace coordinate cells with an accessible top-right map icon for valid event coordinates. Add `MapView(latitude: Double, longitude: Double)` using the existing independent MapKit preview with mount/session/request guards and map destruction on removal. Preserve existing asset edits and event metadata/evidence.
- **Implementation**: The icon opens the crystal map modal with the event's exact coordinate pair. Invalid/missing coordinates offer no map action; direct invalid MapView inputs show an unavailable message. Marker location is read-only, while pan/zoom remain available.
- **Verification**: Source/API and task-relative diff/whitespace/status review. No build, tests, live browser, JWT, or map-network execution was authorized or run. Evidence: `.artifacts/planning/kardex-map-view-20261022/`.

---

## PUSH-FREQUENCY-001 — Grouped personal push preferences

- **Completed**: 2026-10-19
- **Approved scope**: Seven group-frequency selectors in `CustTaskAuthorizationView`, explicit `notificationsSaveSettings` arguments, and the seven matching recipient categories in communication settings.
- **Reviewed plan**: Load personal push preferences from the shared AlertManagerConfiguration; save every group through the existing request; apply local values only after success. Keep the existing PWA reminder controls and add controls for Money, Cash control, Orders, Approvals, Fiscal documents, Inventory and assets, and Account security.
- **Chunks/IDs**: API-001, API-002, SWWEB-003.
- **Completion criteria**: All seven selectors match the shared request/model; recipient categories match; focused source parsing, contract/diff and status checks pass. Builds/tests/browser verification require separate confirmation.
- **Status**: Source implementation complete. Formatter parsing and contract/group/selector/whitespace/status checks passed; all seven personal settings reach the request and update local configuration after success. Builds, tests, browser behavior, and push dispatch remain unverified. No commit created.

## TRIP-LOCATION-ITEM-DELETE-001 — Cancel a Saved Location from the Trip Editor

- **Completed**: 2026-10-09
- **Status**: Implemented; focused App build passed, browser/server behavior unverified.
- **Scope/IDs**: `ManageLocationItem`, its `CreateTripView` caller; `SWWEB-001/002/003`, `API-001/002/003`, `SEC-001`.
- **Implementation**: Added a bottom-left red crystal Eliminar button for saved `.location` entries. User confirmed saved-location cancellation; the action sends the linked `locationId`, retaining the database record through the existing `deleteLocation` endpoint. Existing confirmation/error conventions and pending-call protection are used. Only API success invokes the optional deletion callback, closes the editor and applies existing local picker/selection cleanup. No `removeLocation` call was added.
- **Verification**: Changed sources parsed successfully. The previously approved focused App build passed (`Build of target: 'App' complete! (94.33s)`) after restoring the exact two revisions already pinned in Package.resolved. Source/contract/flow and task-relative diff/whitespace/status/staging checks passed; dependency pins and unrelated user work preserved. Evidence: `.artifacts/planning/trip-location-item-delete/`.
- **Limits**: No real cancellation, browser session, test suite, commit or deployment was executed.

---

## ASSET-CAMERA-PAYLOAD-001 — Include Camera Photos in Asset Creation

- **Completed**: 2026-10-09
- **Scope**: `CreateAssetItemView.create()` image payload lookup; `SWWEB-001/003`.
- **Implementation**: At the user's request, reverted the broader camera changes. The sole source change falls back from the existing upload registry to `imageRefrence` by ordered view ID when building `items[].images`. Existing camera handlers, state, readiness checks, removal behavior and upload logic are retained.
- **Verification**: Frontend parsing and the previously approved focused App build passed (`Build of target: 'App' complete! (58.02s)`). The diff against the original task snapshot contains only the payload lookup; status/staging and dependency pins are unchanged.
- **Evidence**: Minimal task-relative diff and validation recorded in `.artifacts/planning/asset-camera-payload/`; no live camera upload, server mutation or commit.

---

## ASSET-REGISTRATION-STORE-001 — Select the Asset Registration Store

- **Status**: Implemented; focused App compilation passed, browser/server behavior unverified
- **Completed**: 2026-10-09
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `API-001`, `API-002`
- **Implementation**: Completed InitiateAssetItemView's store TODO with a required crystal selector defaulting to the embedded store. The initiation callback returns a context with the chosen physical store, preserving store/warehouse mode and customer/subcustomer records. AssetView forwards that context into both creation paths; batch children and both existing createAssettem calls retain it. Single/batch forms show the selected store. The existing map prerequisite now checks the chosen store instead of blocking selection on the old base store.
- **Validation evidence**: All four sources passed final frontend parsing. The previously user-approved final focused App build passed (`Build of target: 'App' complete! (58.49s)`). Two missing already-pinned dependency revisions were restored to the cache and their contracts re-reviewed; Package.resolved stayed unchanged. An unsupported initial dropdown preset was corrected under a reviewed plan amendment using Option.selected. Source/contract traces covered four context cases, defaults/alternative stores, validation, native selection state, single/batch/staged propagation and classification scope. Task-relative diff/whitespace, status/staging and snapshots passed.
- **Limits**: No test suite, live browser/server asset creation or deployment was executed. Evidence: `.artifacts/planning/asset-registration-store/AUDIT.md` and `FLOW_REVIEW.md`.
- **Commit**: Not created.

---



## API-TRIP-STATUS-FILENET-001 — Store trip-status evidence once in fileNet

- **Date**: 2026-10-09
- **Status**: Implemented; source/path/diff audit passed. No build, test or live upload/database check ran without explicit permission.
- **Architecture**: Server API-002/API-003/DATA-002/DATA-003/SEC-003; PWA API-002/SWWEB-001/SWWEB-003.
- **Implementation**: ChangeTripStatus reads staged asset-item evidence from `/var/www/(sitio)/iCatch/`, saves each original and available og_/thump_/wap_ variants once to `/mnt/volume1/sites/(sitio)/fileNet/`, and shares each saved filename between trip/merchandise CustFiles and commercial-asset CustGeneralFiles/Kardex metadata. Removed the second copy that collided after the shared assetItem path changed to fileNet. Kardex viewing explicitly uses the order/fileNet URL, covering older pinned helpers that still resolve assetItem to CDN. Filename validation, off-event-loop I/O, staged originals and failed-transaction cleanup are retained.
- **Verification**: Read the current shared and pinned path/URL definitions, PWA upload/status/preview/wrapper flow, server copy variants/cleanup and both metadata links; reviewed regular-merchandise/asset/no-media/failure cases and task-relative diffs. Whitespace and final status reviewed; existing PWA edits/dependency pins preserved. Evidence: `.artifacts/planning/trip-status-filenet/`.
- **Commit**: Not created.

## API-ASSET-KARDEX-RESPONSE-001 — Resolved asset-item history response

- **Date**: 2026-10-09
- **Status**: Implemented; source/contract/diff review complete. Compilation awaits separate user confirmation; live database/browser checks were not run.
- **Architecture**: API-001/API-002/API-003; server DATA-002/DATA-003/SEC-003; PWA SWWEB-001/SWWEB-002/SWWEB-003.
- **Implementation**: Server batch-loads related rows from the authenticated tenant and maps every persisted page event into TCFireSignal's response object, preserving event/image order, filters, pagination and integrity metadata. Missing notes/users use response-only placeholders to satisfy the current required contract; no history is dropped or fake record persisted. PWA shows location names, actor usernames, note content and read-only evidence; its existing typed API wrapper already decodes the new response.
- **Verification**: Shared constructor and projection reviewed field by field; all five location cases, empty ID sets and absent relations traced. Task-relative added-line whitespace/diff/status review passed; unrelated transition-service and PWA edits were preserved. Evidence: `.artifacts/planning/asset-item-kardex-response/`.
- **Commit**: Not created.

## ASSET-SERIAL-SCANNER-001 — Mobile Scanner for Asset Serial Entry

- **Status**: Implemented; focused App compilation passed, browser/mobile behavior unverified
- **Completed**: 2026-10-09
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `WS-001`, `WS-002`, `SEC-001`
- **Implementation**: Completed CreateAssetItemView.addSeries with Work's mobile scanner request arguments and a per-request correlation UUID. The existing serial icon now requests the scanner; a matching same-session requestMobileScannerComplete event fills the bound serial, trimming outer whitespace without applying folio/URL transformations. Initiation guards, consumed/superseded IDs and removal/session checks prevent duplicate or late results. The WS subscription captures the form weakly and ignores detached views. Manual entry, explicit submission and existing media/warranty flows remain.
- **Validation evidence**: Frontend parsing and the previously user-approved focused App build passed (`Build of target: 'App' complete! (234.96s)`). Source traces reviewed acknowledgements/errors, empty/manual serials, duplicate requests/events, overlapping forms, superseded scans, completion-before-acknowledgement and removal/session changes. Task-relative source/doc diff, added-line whitespace, status/staging and unchanged dependency-pin checks passed; preexisting user edits are preserved.
- **Limits**: No test suite, live mobile scanner/notification session, server asset mutation or deployment was executed. Evidence: `.artifacts/planning/asset-serial-mobile-scanner/AUDIT.md` and `EVENT_REVIEW.md`.
- **Commit**: Not created.

---

## ASSET-HEADER-SEARCH-001 — Search Asset Units by Folio or Service Card

- **Status**: Implemented; focused App compilation passed, browser behavior unverified
- **Completed**: 2026-10-09
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `SEC-001`
- **Implementation**: Completed CustAssetsView's header TODO with a crystal search field and magnifying-glass button; Enter/click share one explicit handler. Formatted service/legacy QR cards load through getWarrantyCard(.code), accept only .asset cards and open their linked orderId as an asset item UUID. Other card types show an unsupported alert; missing links use the existing error presentation. Ordinary input opens by .folio. Local pending controls prevent duplicate card requests, while request/removal/session guards reject delayed results.
- **Validation evidence**: Frontend parsing and the previously user-approved focused App build passed (`Build of target: 'App' complete! (101.27s)`). Source traces covered empty/plain input, each card/error path, repeated submission, removal and session changes. Task-relative source/doc diff, added-line whitespace, status/staging and unchanged dependency-pin checks passed; preexisting user edits are preserved.
- **Limits**: No test suite, live browser/scanner run or server mutation was executed. Evidence: `.artifacts/planning/asset-header-search/AUDIT.md` and `EVENT_REVIEW.md`.
- **Commit**: Not created.

---

## ASSET-INVENTORY-ASYNC-FILTER-001 — Progressive Asset Inventory and Local Search

- **Status**: Implemented; focused App compilation passed, browser responsiveness unverified
- **Completed**: 2026-10-09
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`
- **Implementation**: Replaced full-payload inventory ForEach construction with one row per scheduled callback using the order-folio timing pattern. Item updates, debounced query changes and removal invalidate stale renders. AssetView's inventory header now filters normalized folio/optional serial/name locally while preserving the full items array/count. One persistent field/controller keeps subscriptions stable across reloads; reattachment restores the wrapper ownership cleared by Web removal. Empty inventory/no-match messages remain distinct.
- **Validation evidence**: Both files passed frontend parsing. The previously user-approved final focused App build passed (`Build of target: 'App' complete! (79.28s)`). The missing already-pinned TCFireSignal revision was fetched into its cache; Package.resolved stayed byte-for-byte unchanged. Source traces covered initial/empty inventories, filtering/clearing, updates/appends, reload/removal and listener ownership. Task-relative diffs/whitespace, source snapshots and repository status/staging checks passed.
- **Limits**: No test suite, browser performance run or server mutation was executed. Filtering and DOM clearing remain synchronous; expensive row construction yields between callbacks. Evidence: `.artifacts/planning/asset-inventory-async-filter/AUDIT.md` and `EVENT_REVIEW.md`.
- **Commit**: Not created.

---

## TRIP-LIST-STATUS-SYNC-001 — Synchronize Beta Status Changes with Trip Dashboard

- **Status**: Implemented; focused App compilation passed, live browser behavior unverified
- **Completed**: 2026-10-09
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `STATE-001`, `SEC-001`
- **Cause and implementation**: Work folio search supplied an empty beta status callback, and Followup updated only its own list. Successful same-session beta changes now notify the mounted trip dashboard independently of the caller callback. The dashboard owns a weak mount-scoped reference, updates matching trip status/cards/counters idempotently, and preserves acknowledgements made during an in-flight list request when that response arrives. Later requests remain server-authoritative; removal and session guards reject stale-view responses.
- **Validation evidence**: Both files passed Swift frontend parsing. The previously user-approved focused App build passed (`Build of target: 'App' complete! (69.55s)`). Source traces reviewed each entry point, all valid status transitions, duplicate callbacks, failure/session changes, detail closure, list response races and dashboard removal/replacement. Task-relative diff/whitespace, source snapshots, repository status/staging and dependency-pin checks passed.
- **Limits**: No test suite, browser or server mutation was run. Evidence: `.artifacts/planning/trip-list-status-sync/AUDIT.md` and `EVENT_REVIEW.md`.
- **Commit**: Not created.

---

## TRIP-SUMMARY-STATUS-001 — Current Trip Status in Beta Summary

- **Status**: Implemented; focused App compilation passed, browser rendering unverified
- **Completed**: 2026-10-09
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`
- **Implementation**: Added Estatus immediately before Creado in the top trip summary, using the existing metric styling and shared Spanish status descriptions. A persistent value Div binds to the existing status state, reflecting successful API changes immediately and following server refreshes. Six explicit columns accommodate the account and five summary metrics.
- **Validation evidence**: Swift frontend parsing and the previously user-approved focused App build passed (`Build of target: 'App' complete! (64.61s)`). Source review covered all four descriptions, initial state, API success/error, server refresh and removal cleanup. Baseline-relative diff/whitespace and repository status/staging checks passed; API, themes, dependencies and unrelated user edits are preserved.
- **Limits**: No test suite or browser/server session was run. Evidence: `.artifacts/planning/trip-summary-status/AUDIT.md`.
- **Commit**: Not created.

---

## WORK-FOLIO-SINGLE-001 — Prevent Duplicate Work Code Loads

- **Status**: Implemented; focused App compilation passed, browser/scanner behavior unverified
- **Completed**: 2026-10-09
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`
- **Cause and implementation**: The work input's key-up timer and onEnter subscriber both submitted formatted codes, while earlier timers remained eligible. A controller-owned generation token now invalidates older timers on subsequent edits, any search submission and DOM removal. Enter/NumpadEnter and ignored event keys do not schedule automatic searches. Automatic searches use the normalized snapshot and clear immediately; empty submissions do not minimize the result view, and fallback results retain the submitted term.
- **Validation evidence**: Swift frontend parsing and the previously user-approved focused App build passed (`Build of target: 'App' complete! (142.10s)`). Reviewed actual Web/InputText subscriber behavior and source traces for Enter before/after automatic submission, click/mobile submission, ignored keys, input changes, normalized separators and removal. Authored-line whitespace and repository status/staging checks passed; concurrent blank-line spacing was preserved and the latest source parsed again. Lookup branches and dependency pins are unchanged.
- **Limits**: No test suite, browser or hardware-scanner session was run. Evidence: `.artifacts/planning/work-folio-single-search/AUDIT.md` and `EVENT_REVIEW.md`.
- **Commit**: Not created.

---

## TRIP-CAMERA-FLOW-001 — Nonblocking Trip Status Camera and Upload Flow

- **Status**: Implemented; focused App compilation passed, device/upload behavior unverified
- **Completed**: 2026-10-08
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `WS-001`, `WS-002`, `SEC-001`
- **Implementation**: ConfirmTripStatusUpdate requests the asset camera with `eventid:nil`/multiple captures and no request-time placeholder, cameraEventId, isCameraPending or cancel-camera control. New capture IDs bind to the latest requested merchandise row; existing owners and terminal IDs survive row switches and duplicate/delayed events. Confirmation stays available and includes only completed images. Per-file local uploads, counters, first completed avatar and MediaViewer gallery remain intact.
- **Validation evidence**: Swift frontend parsing and the previously user-approved focused App build passed (`Build of target: 'App' complete! (69.48s)`). Source traces reviewed capture duplication, row switching, cancellation/late completion, HTTP/WebSocket races, completion order and removal. Baseline-relative diff/whitespace/status/staging checks passed; ManagePOC, MediaViewer and dependency pins were unchanged.
- **Limits**: No test suite or browser/mobile/server upload session was run. Selected/initiate messages carry only event ID, so new unassigned captures follow the latest requested merchandise row. Evidence: `.artifacts/planning/trip-status-upload-parity/AUDIT.md` and `EVENT_REVIEW.md`.
- **Commit**: Not created.

---

## GET-TRIP-HYBRID-001 — GetTrip UUID/Folio Contract Usage

- **Status**: Completed; focused App compilation passed
- **Completed**: 2026-10-08
- **Chunks/IDs**: `API-001`, `API-002`, `API-003`, `SWWEB-001`, `SWWEB-002`, `SWWEB-003`
- **Implementation**: GetTrip wrapper and beta detail presenter accept shared `HybridIdentifier`. Existing trip-list/followup opens and post-status refreshes use `.id(UUID)`; the presenter also accepts `.folio(String)`. Shared response, transport/error behavior and UUID status callbacks are preserved.
- **Validation evidence**: All four modified files passed syntax parsing. A limited compile-only check of the exact updated request/wrapper/presenter logic passed for both identifier cases. The user-approved `swift build --disable-sandbox --target App --jobs 4 --disable-automatic-resolution` succeeded after fetching the fixed pinned revisions; only existing warnings remained. Focused diff, whitespace, staging, lockfile and repository status checks passed.
- **Scope**: No dependency pins, tests, browser/server execution, staging or commits. Evidence: `.artifacts/planning/get-trip-hybrid-contract/AUDIT.md` and `build-pinned.log`.

---

## TRIP-STATUS-COLORS-001 — Crystal Trip Action Colors

- **Status**: Implemented and source-audited; browser rendering unverified
- **Completed**: 2026-10-08
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`
- **Implementation**: Start/complete use green crystal button modifiers; cancel uses the existing red crystal palette. Trip-scoped selectors override the blue control defaults and supply matching hover/focus accents and disabled dimming. Status visibility, callbacks and 35px sizing are preserved.
- **Validation evidence**: Both Swift files passed frontend syntax parsing. Baseline-relative source diff, added-line whitespace, CSS cascade and repository status were reviewed. No repeated package build or tests were run; the earlier approved App build remains blocked by the unavailable pinned TCFundamentals revision. Evidence: `.artifacts/planning/trip-status-button-colors/AUDIT.md`.
- **Commit**: Not created.

---

## TRIP-STATUS-API-001 — Complete Beta Trip Status API Handoff

- **Status**: Implemented; full build blocked by dependency resolution, live behavior unverified
- **Completed**: 2026-10-08
- **Chunks/IDs**: `API-001`, `API-002`, `SWWEB-003`, `SEC-001`
- **Implementation**: The client wrapper encodes trip ID, status, comment and merchandise media using the updated shared request. Beta status actions disable during submission, retain status on errors, and update the trip and parent list only after an .ok response. Session changes suppress late responses. A successful response can still notify the parent after the detail closes.
- **Validation evidence**: Both modified Swift files passed syntax parsing. An isolated compile-only type check of the exact shared DTOs, wrapper and changeStatus method passed with unrelated transport/presentation dependencies scaffolded. Focused diff/whitespace/status review passed. No live server mutation or test suite was run.
- **Build**: The previously authorized focused App build was retried and still fails on unavailable pinned TCFundamentals revision `25fd6294b7ccbca6a5542769e9dadbb709121988`. Dependencies and lockfile were left unchanged. Evidence: `.artifacts/planning/trip-status-api/AUDIT.md`.
- **Commit**: Not created.

---

## TRIP-STATUS-CONFIRM-001 — Beta Trip Status Confirmation and Merchandise Images

- **Status**: Implemented; full build and browser/upload verification blocked or unperformed
- **Completed**: 2026-10-08
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`; API contracts and server status authority preserved
- **Implementation**: Added state-specific actions in the 35px right-side status grid, a two-column crystal confirmation form with required cancellation comments and merchandise image uploads/camera capture, and a shared viewer gallery with clickable thumbnails. The callback passes typed status/comment/media to beta `changeStatus`; the follow-up API integration is recorded in TRIP-STATUS-API-001.
- **Validation evidence**: All three Swift files passed syntax parsing; the confirmation/viewer passed a limited cached-module type check using the exact local media contract and temporary compatibility adjustments. Task-only diffs and focused whitespace/status checks passed; existing user changes were preserved.
- **Build/tests**: User authorized a focused build. `swift build --product App --jobs 4 --skip-update` ultimately failed dependency resolution on unavailable TCFundamentals revision `25fd6294b7ccbca6a5542769e9dadbb709121988`. Cached TCFireSignal also lacks `ChangeTripStatusMedia`. No test suite or browser/upload session was run. See `.artifacts/planning/trip-status-confirmation/AUDIT.md` for limitations and logs.
- **Commit**: Not created.

---

## CARTA-PORTE-ICONS-001 — Merchandise Attachment/Camera Icons

- **Status**: Implemented; static source/asset review only, compilation/runtime unverified
- **Completed**: 2026-10-07
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-003`
- **Implementation**: Completed both `CartaPorteMerchendise` icon TODOs using a shared vertical group of existing white clip and remote-camera assets with 24px sizing and Spanish image labels/tooltips. Both row modes reserve the 50px icon column; removable rows retain their original delete action. This is an icon-only change, with no new upload/camera handlers.
- **Validation evidence**: Verified static asset paths, vertical spacing/column sizing, both branches and unchanged remove callback/fiscal data. Reviewed the task-only diff, whitespace, git status and existing staging. Evidence: `.artifacts/planning/carta-porte-merchandise-icons.md` and `.artifacts/planning/carta-porte-merchandise-icons.diff`.
- **Build/tests**: Not run, following the user's non-build-only instruction. No browser execution performed.
- **Commit**: Not created.

---

## ASSET-LIST-SCOPE-001 — Updated Asset Listing Location Contract

- **Status**: Implemented; non-build source review completed, compilation/runtime unverified
- **Completed**: 2026-10-06
- **Chunks/IDs**: `API-001`, `API-002`, `SWWEB-001`, `SWWEB-003`
- **Implementation**: Updated trip store/warehouse listing cases to pass the new `storeId`/`account` arguments with the trip's customer account. The picker matches location/ID plus owning account for those scopes and matches subaccount ownership for subaccount scope, retaining results whose current custody differs. The existing shared request/response POST wrapper remains compatible and unchanged.
- **Validation evidence**: Reviewed every app listing-type consumer against local/shared GitHub main contract and local backend query; inspected task-only diffs, callback/selection preservation, whitespace, git status and staging. Task changes introduce no whitespace errors; tracked-file whitespace findings predate this task. Evidence: `.artifacts/planning/list-asset-items-account-scope.md` and `.artifacts/planning/list-asset-items-account-scope.diff`.
- **Build/tests**: Not run, following the user's non-build-only instruction. No browser execution performed.
- **Commit**: Not created.

---

## TRIP-ASSET-POSITION-001 — Asset Picker Modal Frame

- **Status**: Implemented; non-build source review only, browser behavior unverified
- **Completed**: 2026-10-06
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`
- **Implementation**: Gave `SearchComertialAsset` the established full-overlay absolute root frame so its fixed `VPopUp` has a correctly sized containing block inside the translated `SuperView`. Existing popup sizing/scrolling and asset filtering/selection remain in place.
- **Validation evidence**: Compared the root frame with working address/customer dialogs, inspected host translation and viewport-limited popup/body rules, reviewed the task-only diff, and checked whitespace/status/staging. Evidence: `.artifacts/planning/search-commercial-asset-position.md` and `.artifacts/planning/search-commercial-asset-position.diff`.
- **Build/tests**: Not run, following the user's non-build-only instruction. No browser execution performed.
- **Commit**: Not created.

---

## TRIP-ADDRESS-001 — Confirm Incomplete Store Addresses

- **Status**: Implemented; non-build source review completed, compilation and runtime behavior unverified
- **Completed**: 2026-10-06
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `STATE-001`
- **Implementation**: Added the prefilled `ConfirmAdddressLocationView` with required address/state/coordinate validation, lookup, and an independently owned map preview. Incomplete store selection opens confirmation and resumes `renderLocation` only with the saved/reloaded store. Existing `loadStore`/`saveStore` contracts preserve loaded non-address metadata and configuration. Matching global/order caches refresh before resumption; session changes and removed pickers cannot receive late results.
- **Validation evidence**: Reviewed the task-only diff against saved working-file baselines, save argument/model mappings, required-field and coordinate guards, failure/cancellation paths, and map/child cleanup. Focused tracked-file `git diff --check` passed. Source/navigation and state docs were synchronized. Final status review preserves pre-existing user work and staging.
- **Build/tests**: Not run; the user explicitly selected non-build checks only. No browser execution performed.
- **Evidence**: `.artifacts/planning/confirm-address-location.md` and `.artifacts/planning/confirm-address-location.diff`.
- **Commit**: Not created.

---

## UI-USER-CONFIG-001 — Dark-Crystal User Configuration View

- **Status**: Implemented; build and browser verification not run without the required user confirmation
- **Completed**: 2026-08-04
- **Chunks/IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `SEC-001`
- **Goal**: Rebuild the user configuration detail view as a responsive dark-crystal surface populated exclusively from `CustComponents.GetUserResponse`.
- **Implementation**:
  - Replaced the incomplete two-column shell with a response-driven profile sidebar, live permissions, KPI summaries, editable personal/contact fields, credential controls, operational summaries, schedule/preferences, financial summaries, and inventory cards.
  - Added a scoped crystal theme with layered translucent surfaces, cyan hierarchy rails, graphite section bars, responsive breakpoints at 1080, 760, and 420 pixels, and reduced-motion behavior.
  - Kept password and PIN state empty, avoided secret/debug logging, retained group/supervisor/permission lookups, and rendered honest empty states instead of demo records.
- **Validation evidence**:
  - `swiftc -frontend -parse` passed for the updated view and new theme.
  - Focused trailing-whitespace inspection passed for the task files.
  - All referenced local media assets were verified under `Sources/Service/skyline/media`.
  - Focused response-property, responsive-theme, and secret/debug-log searches passed.
  - The scoped diff and repository status were reviewed; unrelated pre-existing warranty, communication, layout, and work-controller changes remain untouched.
  - Build/test and browser validation were not run because the user did not grant the separately required confirmation.
- **Documentation sync**: The new theme stays within the existing `TierraCeroCustomUI/Theme` source area, so source-map, module, and architecture ownership documents remain current.
- **Commit**: Not created; commits require explicit user request.

---

## DOC-001 — Agent Governance Bootstrap

- **Status**: Completed
- **Completed**: 2026-07-08
- **Chunks/IDs**: `APP-*`, `SWWEB-*`, `API-*`, `WS-*`, `PWA-*`, `SEC-*`, `STATE-*`
- **Goal**: Create root `AGENTS.md` and `.agent/**` governance docs adapted from the supplied example archive to PWASkyline.
- **Files created**: 36 total — root `AGENTS.md` plus 35 Markdown files under `.agent/**`.
- **Validation evidence**:
  - `project.detect_docs` detected root `AGENTS.md` and `.agent/ARCH_INDEX.md`.
  - `.agent/**/*.md` glob returned the expected governance, architecture, skill, and template docs.
  - Git status showed only `AGENTS.md` and `.agent/` added by this task; pre-existing source changes remained untouched.
- **Notes**: `MASTER_WORKFLOW.md` was included as a compatibility router for tooling that expects a master workflow file, with canonical workflow authority remaining in `WORKFLOW.md`.

---

## ERROR-REPORTING-001 — Centralized Error Reporting

- **Status**: Completed
- **Completed**: 2026-07-16
- **Chunks/IDs**: `API-001`, `API-002`, `SEC-001`, `SEC-002`, `STATE-001`
- **Goal**: Persist, prioritize, retry, sanitize, and deliver App transport/API decoding diagnostics without blocking existing user callbacks.
- **Implementation**:
  - Centralized the three `sendPost` overloads and protected `API.v1.reportError` from recursive reporting.
  - Added shared four-level priority, diagnostic context/record models, IndexedDB persistence, atomic multi-tab claims, 10-minute retries, duplicate merging, and 60-day retention.
  - Migrated API decoding through `decodeAPIResponse` and integrated launch, activation, session restoration, login, and online triggers.
- **Validation evidence**:
  - App source compilation completed; native linking remains blocked by pre-existing missing `ShowSuccess`, `ShowAlert`, and `ShowError` symbols.
  - JavaScript syntax validation passed and priority ordering/rank checks returned `high, med, low, zero` / `0,1,2,3`; schema version 2 migrates legacy `medium`/`critical` values.
  - In-browser IndexedDB validation passed duplicate merging/escalation, priority-first claiming, cleanup, delivery/failure metadata updates, and two simultaneous claims without duplicate IDs.
  - Webpack compiled and included `errorReportingIndexedDB.js`, then stopped on the pre-existing broken `javascript-kit-swift` local symlink.
  - Source audit found 549 `decodeAPIResponse` calls in 548 API files and no direct `JSONDecoder().decode` calls under `Sources/App/API/**` outside the intentionally isolated report endpoint decoder variable.
- **Notes**: Public output trees were not regenerated. Persistence and delivery use `TCFundamentals.ErrorReportingPriorty` directly.

## DATA-PAYMENT-DOWNPAYMENT-001 — Explicit order downpayments

- **Date**: 2026-10-07.
- **Status**: Implemented and source-audited; builds/tests and database execution were not run because they require separate user authorization.
- **Scope**: TCFundamentals payment protocol/full/quick values and PaymentObject; TCFoundation table/new-tenant default/conversion; TCFireSignal order AddPayment request/client; server order creation, payment persistence and report/get-charge projections; PWA payment form callbacks, service/rental/existing-order submission, split report and CSV totals; manual existing-tenant SQL.
- **User decision**: Only explicitly selected downpayments are true; neither order creation nor a zero balance infers the classification. Older payloads and new constructors default false.
- **Report semantics**: General payments and downpayments partition the existing payment list; each has a subtotal, with a combined total retaining the existing payment-add/adjustment-subtract arithmetic. CSV includes classification, both groups and subtotals, and the combined total. Existing historical rows remain false unless deliberately updated.
- **Deployment**: Run SkylineServer `Scripts/Database/AddCustAcctPaymentsDownpayment.sql` for each existing tenant before deploying the coordinated shared/server/PWA changes. No database command was executed.
- **Evidence**: SkylineServer `.artifacts/planning/downpayment/audit.md` records exact files and non-build checks. Four payload field/key/decoder sets match; all eight form callbacks adopt the flag; baseline-relative whitespace checks pass for every changed source file. Existing unrelated staged/unstaged work was preserved.
- **Git**: No staging or commit was performed by this agent. Shared package statuses became clean through external Git activity during the session.

---

## ASSET-AVATAR-GALLERY-RESTORE-001 — Reapply the avatar-first image gallery

- **Completed**: 2026-10-13.
- **Status**: Restored and source-audited; browser/build behavior remains unverified.
- **Architecture IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`.
- **Implementation**: Restored the optional image-list initializer, avatar-first ordering, up to four medium selection dots, and selected-image MediaViewer opening in `CustAssetsAvatarUploader`; reconnected the asset-item image list. Preserved the 22px upload icon, current layout, newer MediaViewer and unrelated pending user edits.
- **Validation**: Reviewed the baseline-relative patch, image/default/selection/upload handling, existing viewer selected-index support, and final git status. No builds, tests, full compilation, browser execution, staging or commit.
- **Evidence**: `.artifacts/planning/reapply-avatar-gallery/plan.md` and `reapplied.diff`.

---

## STORE-USERS-SCROLL-001 — Bound and scroll the store user list

- **Completed**: 2026-10-14.
- **Status**: Implemented and source-audited; browser/build behavior remains unverified.
- **Architecture IDs**: `SWWEB-001`, `SWWEB-002`.
- **Implementation**: Added explicit zero flex basis/height, zero minimum height and automatic overflow to `StoreView.usersContainers`, preserving its existing theme and all loading/card interactions.
- **Verification**: Reviewed the surrounding bounded flex/grid layout and task-only diff; patch applicability and added-line whitespace checks passed. No build, test, full compilation, browser execution, staging or commit.
- **Evidence**: `.artifacts/planning/store-user-list-overflow/plan.md`, `change.diff`, and `audit.md`.

---

## ASSET-ITEM-EDIT-001 — Edit supported asset-item details

- **Completed**: 2026-10-14.
- **Status**: Implemented and source-audited; browser/build behavior remains unverified.
- **Architecture IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `API-001`, `API-002`.
- **Implementation**: Editable name, serial, current cost, section/subsection controls and a crystal Guardar Cambios action in dataColumn. Loads scoped hierarchy options while preserving existing IDs on failure; validates exact cents and selected parent/child IDs; sends the loaded UUID through the existing wrapper and refreshes authoritative details/notes. The user confirmed other metadata stays read-only. Existing gallery, map, Kardex and service-card flows are preserved.
- **Dependency**: Deploy the companion SkylineServer updateAssettem persistence/transaction fix. No shared contract, wrapper or migration changes were needed.
- **Verification**: Reviewed request/response and server mappings, scoped catalogs, initialization/change/failure/no-op/removal/session paths, exact-cent parsing and focused diff/status. No build/test/full compile, browser/database execution, staging, commit or deployment.
- **Evidence**: `.artifacts/planning/asset-item-editing/plan.md`, `change.diff`, and `audit.md`.

---

## STORE-USERS-SPACE-001 — Fill the store workspace while retaining user scroll

- **Completed**: 2026-10-14.
- **Status**: Implemented and source-audited; fixed browser/build behavior remains unverified.
- **Architecture IDs**: `SWWEB-001`, `SWWEB-002`.
- **Implementation**: Changed the parent selected-store display binding from block to flex and added matching none/flex visibility to both new-store creation paths. The existing bounded card grid can now fill the workspace; usersContainers retains its scroll sizing and user actions/loading are unchanged.
- **Verification**: Inspected the supplied recording, traced the CSS/inline-display mismatch, reviewed the task-only diff and final status/content preservation. No builds, tests, full compilation, live-browser execution, staging or commit.
- **Evidence**: `.artifacts/planning/store-user-list-spacing/plan.md`, `change.diff`, and `audit.md`.


## ASSET-AVATAR-SINGLE-PREVIEW-001 — Single asset photo preview with five dots

- **Completed**: 2026-10-14
- **Scope/IDs**: `CustAssetsAvatarUploader`, `AssetItemView.mediaColumn`; `SWWEB-001/002/003`.
- **Implementation**: Removed the separate lower thumbnail grid and its unused private helpers. Raised the uploader's preview dot limit to five. Existing dot selection updates only the preview; clicking it opens the full associated image list in MediaViewer at the selected image. Existing upload controls and shared viewer remain unchanged.
- **Verification**: Source-flow and task-relative diff/whitespace/status review; builds/tests and live browser execution were not run without user confirmation. Evidence: `.artifacts/planning/asset-avatar-single-preview/`.
- **Commit**: Not created.


## MEDIA-VIEWER-THUMBNAIL-URL-001 — Preserve thumbnail URL schemes and center icons

- **Completed**: 2026-10-14
- **Scope/IDs**: `MediaViewer.thumbnailName`, thumbnail strip/button styles; `SWWEB-001/002/003`.
- **Implementation**: Replaced NSString filesystem normalization with filename-boundary string insertion, preserving https:// and original query/fragment text while avoiding duplicate thump_ prefixes. Added vertical icon alignment and first/last auto outer margins to horizontally center fitting thumbnail groups while keeping overflowing items accessible.
- **Verification**: Source-flow and baseline-relative diff/whitespace/status review. No builds/tests or browser execution without user confirmation. Evidence: `.artifacts/planning/media-viewer-thumbnail-url/`.
- **Commit**: Not created.


## ORDER-VIEW-INSET-HOLDER-001 — Match point-of-sale holder geometry

- **Completed**: 2026-10-14
- **Scope/IDs**: `TCOrderViewTheme` shell geometry; `SWWEB-001/002/003`.
- **Implementation**: Replaced order-mode full-screen shell overrides with the standalone SalePointView offsets/dimensions (top 25px, left 40px, width minus 100px, height minus 70px) and 24px corners. Existing zero padding and border-box sizing are preserved; internal order controls and the corner icon are unchanged.
- **Verification**: Five-declaration source diff, protected-source hashes, task-added whitespace and git status reviewed. Builds/tests and browser rendering were not run without user confirmation. Evidence: `.artifacts/planning/order-view-inset-holder/`.
- **Commit**: Not created.


## ASSET-AVATAR-DUPLICATE-001 — Reuse the avatar's existing photo entry

- **Completed**: 2026-10-14
- **Scope/IDs**: `CustAssetsAvatarUploader` avatar/upload reconciliation and `AssetItemView` MediaFile mapping; `SWWEB-001/002/003`.
- **Implementation**: Match original and thump_/og_/wap_ image variants using a comparison-only identity that ignores query/fragment suffixes and retains host/directory. Reuse the matched MediaFile instead of prepending a duplicate avatar. The asset detail mapper explicitly associates its isAvatar photo with the nonempty saved avatar preview while preserving original file/ID. Five-dot cap and full selected-image gallery remain intact.
- **Verification**: Screenshot inspection, pinned file-contract/render-order review, source-case walkthrough and task-relative diff/whitespace/status audit. No builds/tests or browser execution without explicit confirmation; the supplied movie was not decoded locally. Evidence: `.artifacts/planning/asset-avatar-duplicate/`.
- **Commit**: Not created.


## TRIP-ITEM-DELIVERY-001 — Deliver individual assets on multi-item trips

- **Implemented**: 2026-10-15; source audit complete. Follow-up focused App compilation passed with the synchronized shared packages; runtime verification remains pending.
- **Scope/IDs**: TripViewBeta, the delivery mode of ConfirmTripStatusUpdate, and CustComertialTrips+DeliverAssetItem wrapper; SWWEB-001/002/003, API-001/002/003, SEC-001.
- **Implementation**: Per user confirmation, Entregar appears only on multi-item in-progress trips for undelivered linked commercial assets. Reuses the status popup's one-item comments, image upload, mobile camera and gallery. Submits the linked asset UUID through the shared contract, serializes mutations, validates matching response identities, marks only confirmed deliveries, adopts server status/auto-completion, notifies the dashboard/caller and refreshes trip/notes with generation/session guards. deliverd markers render for all trip sizes; canceled final movements use neutral wording. Optional destination classification parameters remain nil in this UI.
- **Verification**: Shared local request/response and mutable snapshot contracts reviewed, task-relative diff and whitespace checked, protected-file hashes and git status reviewed. Build permission was requested separately because AGENTS.md requires explicit confirmation; no build/test/browser delivery ran without approval. Repository package pins remain unchanged; cached contracts at implementation time do not include this new API/model field.
- **Evidence**: `.artifacts/planning/trip-item-delivery/plan.md`, `changes.diff`, `flow-review.md` and `audit.md`.
- **Commit**: Not created.

---

## TRIP-EXTRA-DESTINATIONS-001 — Ordered destinations and adaptive route layout

- **Completed**: 2026-10-15.
- **Status**: Implemented and source-audited; build/browser behavior remains unverified.
- **Architecture IDs**: `SWWEB-001`, `SWWEB-002`, `SWWEB-003`, `API-001`, `API-002`, `API-003`.
- **Implementation**: Agregar Destino appears after origin/first destination selection and reuses Seleccionar Destino with explicit append intent, including saved-location/store/subaccount/base-creation paths. Extra stops switch the route to an ordered single-column scrollable list. Primary removal remains locked until extras are removed, including the location editor's guarded deletion. Additional edits/removals and saved-base updates/deletions are handled; selection adapters derive ordered positions. Per-item destination choices are preserved or reconciled to remaining eligible destinations; asset editors offer linked eligible stops. The unchanged createTrip request sends every stop once and applies unique-reference/linked-asset route checks. TripViewBeta uses grid/list presentation based on stop count on each render.
- **Clarification**: The user explained destinations are individual choices when selecting asset items; all route stops belong to one trip and each item retains its own destination.
- **Verification**: Reviewed the shared request and server snapshot-order mapping, complete baseline-relative patch, route mutation/visibility/removal/assignment/submission/refresh paths, whitespace and final tracked-file/status preservation. No builds, tests, compiler parsing, browser/server execution, staging, commit or deployment.
- **Evidence**: `.artifacts/planning/trip-additional-destinations/plan.md`, `change.diff`, and `audit.md`.


## SHARED-PACKAGE-SYNC-001 — Review latest shared contracts and synchronize dependencies

- **Completed**: 2026-10-15
- **Scope/IDs**: TCFireSignal 0ac424b, TCFundamentals 6a9d6ba and their existing App consumers; API-001/002/003, SWWEB-001/003.
- **Implementation**: Existing Package.resolved already pinned the clean local package heads, and App delivery/billingType call sites already matched. Imported the exact pinned commit objects from the local repositories into SwiftPM caches, then resolved using only the existing resolved file. No App source, package manifest, pins, shared package source or unrelated dependency version changed.
- **Verification**: SwiftPM checkouts match both pinned revisions. User explicitly approved the focused App build; `swift build --target App --jobs 4 --disable-automatic-resolution` passed (150.95s), including the delivery wrapper/popup/trip view and current charge callers. The initial resolver's module-cache sandbox failure was resolved with workspace-owned cache paths. Source/contract review, protected hashes, task-relative documentation diff/whitespace and final status checks completed. No test suite or browser/server operations ran.
- **Evidence**: `.artifacts/planning/shared-package-sync/plan.md`, `contract-review.md`, `resolve-retry.log`, `build.log` and `audit.md`.
- **Commit**: Not created.


## ORDER-VIEW-COMPACT-CLEANUP-001 — Apply seven screenshot layout changes

- **Implemented**: 2026-10-15; source/diff audit complete. Approved App build reported no errors in the four layout sources, but failed in concurrent budget/point-of-sale charge changes; browser rendering remains unverified.
- **Scope/IDs**: AccoutOverview toolbar, OrderView status/section headers, EquipmentView inspection/metadata and TCOrderViewTheme; SWWEB-001/002/003.
- **Implementation**: Highlighted reactive toolbar folio replaces the side-panel duplicate. Existing status picker moves to priority/alert row with compact dimensions and unchanged tint/menu/actions. Ten inspection checkboxes replace sliders on existing bindings; Marca/Modelo share a row; diagnosis/resolution add text is smaller. Blue service-letter/contract/map SVGs clarify section headers and address text aligns left. Inset holder, corner icon and unrelated business flows are preserved.
- **Verification**: Source/diff/whitespace and seven-request review; original status-selector body matches after whitespace normalization, ten checkbox bindings retain disabled state, and both rental toggles remain. User approved the focused App build, which exited 1 on missing LoadBudgetObjectSOCDecoder.codeType in three unrelated budget/point-of-sale callers; those files and dependency pins were left intact. No layout-source diagnostics were reported. Browser runtime unverified. Evidence: `.artifacts/planning/order-view-compact-cleanup/`, including build.log and build-errors.txt.
- **Commit**: Not created.

---

## CHARGE-BALANCE-ADJUSTMENTS-001 — Respect counter-charges in balance calculations

- **Completed**: 2026-10-15.
- **Status**: Implemented and source-audited; build/browser behavior remains unverified.
- **Architecture IDs**: SWWEB-001, SWWEB-002, SWWEB-003, API-001, API-002, API-003.
- **Implementation**: App-only BillingType.signedAmount applies adjustment-subtract/other-add to billing-aware order/trip calculations, load/render paths, SOC budget imports, edits, receipts and sales summaries. Locally appended records keep raw prices/classification and sign only displayed/derived values. Forms propagate actual SOC adjustment classification; budget ItemView and SalePointObject retain local direction for new/loaded/copied service entries. Budget/cart balances, edited budget lines and historic service previews apply it. The user's corrected StartServiceOrder.calcBalance is preserved verbatim; its pre-charge row follows the same billingType.
- **Scope**: Product/rental/project/payment-only calculations have no new inferred classification. Aggregate order-report DTOs omit BillingType; fiscal document generation, server/shared models and API payloads remain unchanged.
- **Verification**: Reviewed shared model ownership, complete baseline-relative patch, signed/raw append/edit/reload paths, remaining eligible charge formulas, added-line whitespace, reverse patch applicability, original reference-function preservation and tracked-file/status preservation. No builds, tests, compiler parsing, browser/server execution, staging, commit or deployment.
- **Evidence**: .artifacts/planning/charge-balance-adjustments/plan.md, change.diff, flow-review.md and audit.md.

## ORDER-ADDRESS-CHEVRON-001 — Service address open/close indicator

- **Completed**: 2026-10-16
- **Scope/IDs**: OrderView address header; SWWEB-001/002/003.
- **Implementation**: Reuses Imprimir dropdown/close images and divider, bound to requierServiceAddress. The existing header click and body visibility binding remain unchanged.
- **Verification**: Task-relative diff, asset existence, state/handler trace, whitespace and git status reviewed. No new build/test was authorized for this follow-up; browser rendering unverified. Evidence: `.artifacts/planning/order-service-address-chevron/`.

---

## ORDER-CONSOLE-BOOT-001 — Animate Initial Order Loading

- **Date**: 2026-10-16
- **Status**: Implemented; source-audited, compilation and browser rendering unverified.
- **Scope**: OrderView and TCOrderViewTheme; SWWEB-001/002/003.
- **Implementation**: Mount-first hydration yields between files, charges, equipment and details. Existing cards reveal in a short cyan console sequence with a segmented reticle, fine corner brackets and real section progress. Explicit refresh cancels incomplete startup and keeps its previous parsing order without replaying boot. Deferred callbacks are weak, mount/session/generation guarded, and invalidated on removal; map loading follows hydrated coordinates. Reduced-motion and performance-mode rules suppress motion.
- **Evidence**: Original parse statements preserved in order across four private helpers; task-relative diff and status/hash audit under .artifacts/planning/order-console-boot/ in the chat worktree. Existing financial formulas, row handlers and unrelated edits retained.
- **Limits**: No build or tests run because AGENTS.md requires explicit confirmation. No live browser validation, commit, generated output or deployment.


## ORDER-CONSOLE-BOOT-002 — Remove the Screen Sweep

- **Date**: 2026-10-16
- **Scope/IDs**: TCOrderViewTheme; SWWEB-001/002/003.
- **Implementation**: Removed the body-wide sweep pseudo-element and its keyframes. Refined the local loading HUD with counter-rotating segmented rings, fine frame brackets, calibration ticks and short frame assembly, guided by the supplied YouTube references. Extended performance/reduced-motion fallbacks to the new decoration. OrderView async hydration and business behavior are unchanged.
- **Verification**: Task-relative source/diff/whitespace/status/hash review; no build, tests or live App rendering. AGENTS.md requires explicit confirmation before build/test commands.
- **Evidence**: .artifacts/planning/order-console-no-sweep/ in the chat worktree.


## ORDER-CONSOLE-BOOT-003 — Keep Only the Enlarged Circle

- **Date**: 2026-10-17
- **Scope/IDs**: OrderView.swift and TCOrderViewTheme.swift; SWWEB-001/002/003.
- **Implementation**: The loading overlay now contains only the segmented circle, enlarged from 64px to 144px with proportionate rings. Removed the square panel, visible labels/folio/status, progress bar and decorative brackets/ticks, plus their unused DOM properties, class constants, styles and frame keyframes. A nonvisual accessible status remains. Async hydration, data logic, lifecycle guards, entrance/fade timing and motion fallbacks are preserved.
- **Verification**: Source/diff/whitespace/status/hash audit; no build/tests/Swift parsing or live App rendering because new build/test confirmation was not supplied.
- **Evidence**: .artifacts/planning/order-console-circle-only/ in the chat worktree.


## ORDER-CONSOLE-BOOT-004 — Slow and Soften the Loader

- **Date**: 2026-10-17
- **Scope/IDs**: TCOrderViewTheme and OrderView decorative cleanup; SWWEB-001/002/003.
- **Implementation**: Doubled visual durations/stagger delays, applied 50% opacity only to the circle/rings, and explicitly removed loading-overlay background/shadow/backdrop filtering. Decorative cleanup moves to 1.8s so it follows the final 1.6s card entrance. Actual hydration, readiness, interaction and business logic are unchanged.
- **Verification**: Task-relative source/diff/whitespace/status/hash review; no build/tests/Swift parsing or live App rendering because new build/test confirmation was not supplied.
- **Evidence**: .artifacts/planning/order-console-slower-alpha/ in the chat worktree.


## ORDER-CONSOLE-BOOT-005 — Assemble, Zoom and Fade the Circle

- **Date**: 2026-10-17
- **Scope/IDs**: OrderView loader wrapper/cleanup and TCOrderViewTheme; SWWEB-001/002/003.
- **Implementation**: Circle zoom/fade entry and staggered inner/outer ring assembly hand off to slow counter-rotation. A separate invisible motion wrapper owns readiness-triggered zoom/fade exit, avoiding cancellation of the entry/build when data becomes ready. Exit delay exceeds the longest assembly; cleanup at 2.1s follows exit completion. Retained circle-only presentation, 144px size, 50% alpha, clear background and all quiet-mode/accessibility behavior.
- **Verification**: Source/diff/whitespace/status/hash and timing/animation-ownership review; no builds/tests/Swift parser or live App rendering because explicit build/test confirmation was not supplied.
- **Evidence**: .artifacts/planning/order-circle-assembly-zoom/ in the chat worktree.

- Reference refinement: supplied FujiXerox Launch Gambit opening (0–5s) guides a luminous core/fine tick rim and a stronger 1.55-scale exit. The hand and background are excluded; all effects remain local to the circle.


## ORDER-CONSOLE-BOOT-006 — Complete the Circle in Half a Second

- **Date**: 2026-10-17
- **Scope/IDs**: TCOrderViewTheme and OrderView decorative cleanup; SWWEB-001/002/003.
- **Implementation**: Compressed entry/assembly/rotation and moved wrapper exit to a fixed base-rule timeline: 320ms delay + 180ms fade/zoom = 500ms total. Readiness does not restart or extend the circle. Sped content entry to 240ms with 40/80/120ms offsets; cleanup at 550ms after readiness follows all visual completion. Actual data loading, readiness and business logic are unchanged.
- **Verification**: Source/diff/whitespace/status/hash and fixed timeline/quiet-mode review. No builds/tests/Swift parser or live App rendering because explicit build/test confirmation was not supplied.
- **Evidence**: .artifacts/planning/order-circle-half-second/ in the chat worktree.


## ORDER-CONSOLE-BOOT-007 — Honor Performance Mode Throughout Startup

- **Date**: 2026-10-17
- **Scope/IDs**: TCOrderViewTheme; SWWEB-001/002/003.
- **Implementation**: Performance mode hides the complete order loader in all boot states and disables ready-card animation/transition with explicit opacity/transform restoration. Existing circle-layer suppression stays intact. The existing settings checkbox, persisted setting and live html flag supply the policy; no new setting or JS changes.
- **Verification**: Traced checkbox -> Swift setting -> JS apply -> html flag -> scoped CSS. Reviewed task-relative source/diff/whitespace/status/hash. Normal animation, reduced-motion rule and OrderView data/lifecycle source preserved.
- **Limits**: No builds/tests/Swift parser or live App rendering; explicit build/test confirmation required by AGENTS.md.
- **Evidence**: .artifacts/planning/order-performance-animation-off/ in the chat worktree.


## ORDER-CONSOLE-BOOT-008 — Reveal the Circle After Initial Hydration

- **Date**: 2026-10-17
- **Scope/IDs**: TCOrderViewTheme visibility selector and OrderView timing comment; SWWEB-001/002/003.
- **Runtime finding**: Existing local Chrome session reports performance mode off and reduced motion false. Read-only close/reopen observation showed circle wrapper opacity zero while still loading and at the first ready sample: the fixed timeline elapsed during initial DOM hydration.
- **Implementation**: Overlay remains display:none during loading and first displays in ready state, starting all existing circle effects together for 500ms after the initial build. The 550ms cleanup, durations/keyframes, quiet-mode overrides and actual loading/data behavior are unchanged.
- **Verification**: Runtime reproduction plus focused source/diff/whitespace/status/hash audit. No build/tests/Swift parser or post-fix live App rendering: explicit build/test confirmation required by AGENTS.md.
- **Evidence**: .artifacts/planning/order-circle-visible-ready/ in the chat worktree.

## SUPERVIEW-OFF-CONTRAST-001 — Darken SuperView with performance mode off

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: visualPerformance.js SuperView-only CSS; SWWEB-002/003 and existing PWA-001/002/003 resource boundary.
- **Implementation**: The existing live off-mode flag gives SuperView hosts a 70% translucent black background, including crystal hosts. Existing blur settings, inner surfaces, animations, lifecycle and on-mode treatment are preserved.
- **Verification**: Reviewed selector specificity, off/on exclusivity and the task-relative diff; tracked-file hashes/status preserve unrelated edits. No generated-public refresh, build/test, commit or deployment. Evidence: `.artifacts/planning/superview-off-mode-contrast/` in the attached chat worktree.

## ORDER-CIRCLE-WIDE-INWARD-001 — Start wide and contract the order animation

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: TCOrderViewTheme circle keyframes; SWWEB-001/002/003.
- **Implementation**: Circle entry begins at 1.8 scale and contracts to 1; ring assembly contracts from 1.35 to 1; exit shrinks from 1 to 0.55 with its existing fade. All timing, opacity, rotations, readiness, hydration and motion suppression are preserved.
- **Verification**: Reviewed the three transform-only source substitutions, whitespace, file hashes and status. No builds/tests/compiler or generated-output refresh. Evidence: `.artifacts/planning/order-circle-wide-inward/` in the attached chat worktree.

## ORDER-CIRCLE-GREEN-START-001 — Enlarge circle start to the supplied green outline

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: TCOrderViewTheme entry keyframe; SWWEB-001/002/003.
- **Implementation**: Starts at scale 4, approximately 688px across the outer ring, and fades to 50% opacity there by the 20% entry keyframe before contracting inward. Existing center, final size, 500ms timeline, rotation, exit, readiness and motion suppression remain unchanged.
- **Verification**: Inspected the supplied image, estimated outline dimensions, reviewed the focused keyframe diff, whitespace, tracked-file hashes and git status. No build/test/compiler, output refresh or live-render verification. Evidence: `.artifacts/planning/order-circle-green-start/` in the attached chat worktree.

## ORDER-CIRCLE-FADE-20MS-001 — Start fade-out at 0.02 seconds

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: TCOrderViewTheme motion-wrapper timing; SWWEB-001/002/003.
- **Implementation**: Exit fade/scale now begins after 20ms and runs for 480ms, retaining 500ms total. Existing starting size, fade-in, keyframes, hydration/readiness, cleanup and motion suppression are unchanged.
- **Verification**: Reviewed one source timing declaration, whitespace, candidate equality, hashes and status. No build/test/compiler or generated output refresh. Evidence: `.artifacts/planning/order-circle-fade-at-20ms/` in the attached chat worktree.

## ORDER-CIRCLE-WIDER-MUTED-001 — Widen and desaturate the order circle

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: TCOrderViewTheme circle-only geometry/palette; SWWEB-001/002/003.
- **Implementation**: Initial/20% entry scale increases from 4 to 5. Motion-wrapper palette uses muted RGB 91/130/166 and 146/181/207 for existing blue tokens and explicit border/glow/tick channels, preserving alpha and avoiding a new filter. Outside order colors are unchanged.
- **Verification**: Source/diff, whitespace, candidate equality, hashes/status reviewed. The 20ms exit delay, 480ms fade duration, entry/exit endpoints, rotation and quiet-mode rules remain intact. No build/test/compiler or output refresh. Evidence: `.artifacts/planning/order-circle-wider-muted/` in the attached chat worktree.

## ORDER-CIRCLE-FADE-BEFORE-CENTER-001 — Disappear before completing contraction

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: TCOrderViewTheme circle timing/intermediate scale; SWWEB-001/002/003.
- **Implementation**: Fade-out starts at 20ms and completes at 300ms. Circle contraction spans 500ms with ease-in/out and passes scale 2.2 at 75%, so it becomes invisible while still wider than its compact center. Wide start, muted palette, opacity endpoints, assembly, readiness/hydration, cleanup and motion suppression remain intact.
- **Verification**: Reviewed the three source substitutions and monotonic scale bound (child at least 2.2 times wrapper at least 0.55 = 1.21 through 300ms), whitespace, candidate equality, hashes and status. No build/test/compiler or output refresh. Evidence: `.artifacts/planning/order-circle-fade-before-center/` in the attached chat worktree.

## ORDER-CIRCLE-LIGHT-100MS-001 — Lighten the circle and disappear at 0.1 seconds

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: TCOrderViewTheme circle-only styling/timing; SWWEB-001/002/003.
- **Implementation**: Exit fades for 80ms after the existing 20ms delay, becoming invisible at 100ms. Wide fade-in reaches 50% at 20ms (4% of the contraction timeline). Strokes become 0.5px/1px/1px, ticks narrow, and glows shrink with lower alpha. Initial width, muted palette, hydration/readiness, content animation, cleanup and motion suppression remain unchanged.
- **Verification**: Reviewed focused source substitutions, timing arithmetic, whitespace, candidate equality, tracked-file hashes and status. No build/test/compiler or output refresh. Evidence: `.artifacts/planning/order-circle-light-100ms/` in the attached chat worktree.

## ORDER-CIRCLE-900MS-001 — Extend the animation preview to 0.9 seconds

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: TCOrderViewTheme circle timing and OrderView decorative cleanup; SWWEB-001/002/003.
- **Implementation**: Fade starts at 20ms and ends at 900ms. Contraction spans 1200ms to preserve disappearance before compact center; host cleanup runs at 950ms. Thin strokes, muted colors, initial width, ring assembly, content animation, hydration/readiness and motion suppression are preserved.
- **Verification**: Reviewed focused timing changes, the 900ms fade/950ms cleanup ordering, scale bound, whitespace, candidate equality, tracked-file hashes and status. No build/test/compiler or output refresh. Evidence: `.artifacts/planning/order-circle-900ms/` in the attached chat worktree.

## ORDER-ANIMATION-REMOVE-001 — Remove order-opening animation completely

- **Date**: 2026-10-17
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: OrderView decorative UI and TCOrderViewTheme boot styles; SWWEB-001/002/003.
- **Implementation**: Removed circle DOM/classes, boot presentation attributes, ring/zoom/fade/keyframes, panel entrance motion and the decorative cleanup callback. Loading cards retain their hidden/uninteractive state through existing aria-busy, then appear immediately. Async hydration, readiness, refresh cancellation, session/generation/mount guards, parsing/map behavior and unrelated styling remain intact.
- **Verification**: Reviewed removed references and task-relative diff; hydration/parsing preservation comparison, whitespace, candidate equality, tracked-file hashes/status. No build/test/compiler, generated output refresh or deployment. Evidence: `.artifacts/planning/order-animation-remove/` in the attached chat worktree.

## COMMUNICATION-RECIPIENT-PICKER-001 — Group recipients in two columns and use the user picker

- **Date**: 2026-10-19
- **Status**: Implemented; source/diff audit only. Builds/tests and live rendering unverified.
- **Scope/IDs**: CommunicationProfile layout/recipient editor and shared selector default; SWWEB-001/002/003, SEC-001/STATE-001.
- **Implementation**: Seven existing notification families become header/body cards in two columns, with one-column fallback below 900px. Each event shows saved usernames as removable chips; Agregar usuario opens SelectCustUsernameView for all company users. Cached IDs are excluded, case-insensitive duplicate additions are rejected, and DOM/session guards plus owned picker cleanup protect local edits. The shared selector defaults to the first eligible option. Empty arrays still clear recipients through the unchanged Guardar Cambios/saveCommunicationProfile flow.
- **Verification**: Reviewed source/diff, event/key-path/save preservation, empty/add/duplicate/remove/cancel/stale callback flows, selector exclusion/default, scoped styles, whitespace, candidate equality, tracked-file hashes and status. No builds/tests/compiler, actual configuration save, notification dispatch, generated output refresh or commit. Evidence: `.artifacts/planning/communication-recipient-picker/` in the attached chat worktree.

## TRIP-CONFIRMATION-GLASS-BACKDROP-001 — Remove the black trip-confirmation backdrop

- **Date**: 2026-10-19
- **Status**: Implemented; source/diff audit only. Builds/tests and post-fix rendering unverified.
- **Scope/IDs**: ConfirmTripStatusUpdate backdrop only; SWWEB-001/002/003.
- **Implementation**: Its owned SuperView receives a light 18% tinted glass veil with inline priority; the VPopUp overlay is transparent and has no additional backdrop blur. Existing crystal panel/card surfaces, host blur/performance policy, global dialog settings, validation, upload/camera/media and status/delivery behavior are unchanged. The user's concurrent TripViewBeta edits are preserved.
- **Verification**: Supplied screenshot inspected; read-only local computed-style evidence confirms 70% host and 18% popup layers in performance-off mode. Source/inline-priority/lifecycle and preservation diff, whitespace, candidate equality, tracked hashes/status reviewed. No build/test/compiler, generated refresh, setting toggle, upload or trip mutation. Evidence: `.artifacts/planning/trip-confirmation-glass-backdrop/` in the attached chat worktree.

## BACKDROP-DARKENING-PERFORMANCE-ONLY-001 — Darken backgrounds only in performance mode

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only. Builds/tests and post-refresh rendering unverified.
- **Scope/IDs**: visualPerformance.js backdrop override and ConfirmTripStatusUpdate host exception; SWWEB-001/002/003 and existing PWA resource boundary.
- **Implementation**: Removed the off-mode 70% SuperView override. Existing on-only 65% veil/85% shell overrides retain extra contrast when blur is disabled; off restores normal glass/theme colors. Removed the trip dialog's unconditional inline 18% host exception so it follows the same mode policy; its inner popup remains transparent/unblurred.
- **Verification**: Screenshot/source/cascade review, source preservation comparisons, whitespace, candidate equality, tracked-file hashes/status. All current user edits preserved. No build/test/compiler, generated refresh, mode toggle, trip/account mutation or commit. Evidence: `.artifacts/planning/backdrop-darkening-performance-only/` in the attached chat worktree.

## PDV-SERIAL-INVENTORY-SEARCH-001 — Open the exact inventory item from a serial search

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only. Builds/tests and live behavior unverified.
- **Scope/IDs**: SalePointView inventory search and optional exact-item ConfirmProductView mode; SWWEB-001/002/003, existing API/SEC/state boundaries.
- **Cause**: Both .inventory result branches were empty; the search was cleared without opening anything. Result.i is the inventory ID, not the catalog POC ID. Generic product confirmation otherwise picks first eligible stock.
- **Implementation**: Auto-single/clicked matches resolve pocInventoryDetails, then open the existing product confirmation with parent POC, concrete stock ID and physical store. Exact mode filters available store/concession stock, requires one match, locks quantity/source and displays serial; it rejects duplicates/unavailable/context-changed selections instead of substituting units. Nil-default callers and existing product metadata/pricing/cart math stay unchanged.
- **Verification**: Reviewed shared/wrapper contracts, caller compatibility, single/multiple/store/concession/duplicate/unavailable/stale flows, preserved cart logic, focused diff, whitespace, candidate equality and hashes/status. No build/test/compiler, live sale/cart action, API mutation, generated refresh or commit. Evidence: `.artifacts/planning/pdv-serial-inventory-search/` in the attached chat worktree.

## SYSTEM-STARTUP-CONSOLE-001 — Assemble the initial system console

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff and standalone HTML presentation reviewed. Builds/tests and live App startup unverified.
- **Scope/IDs**: WebSources initial loader, Work startup overlay markup and scoped dashboard startup theme; SWWEB-001/002/003 and PWA-001/002/003.
- **Implementation**: Original lightweight CSS/DOM angular side frames and console assembly around Tierra Cero branding, real progress and the existing Work readiness checks, following the user-supplied Gundam demo. Replaces large rotating orbits and Work sweep/ring. Keeps all readiness/auth/routing/data/completion logic and resource hints; no forced duration, dependency, copied reference code/assets or order-opening animation. The browser loader buffers early progress/error events and targets only its own nodes; performance/reduced-motion modes render it statically. Existing Work-overlay motion suppression remains intact.
- **Verification**: Manually reviewed isolated source HTML at desktop/360px widths, determinate/indeterminate/error and performance presentation. Swift markup/theme reviewed with preserved non-startup logic comparison, focused diff, whitespace, candidate equality and tracked-file hashes/status. No build/test/compiler, generated output refresh, deployment or commit. Evidence: `.artifacts/planning/system-startup-console/` in the attached chat worktree.

## ORDER-PANEL-CONSTRUCTION-001 — Construct the order interface in place

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff and isolated HTML presentation reviewed. Builds/tests and live App rendering unverified.
- **Scope/IDs**: OrderView initial presentation lifecycle and TCOrderViewTheme loading styles; SWWEB-001/002/003.
- **Implementation**: Existing equipment, notes, files, charges, summary and outcome panels expand from thin perspective frames, then reveal their direct children in a short sequence (580ms per panel, delays 0–280ms). No overlay, HUD, logo, extra nodes, asset or dependency. Actual aria-busy/readiness gates the sequence; the initial presentation class is removed after 950ms with weak/mount/session/generation guards and cleared on refresh/removal. Performance, disabled startup effects and reduced-motion disable all construction; hydration visibility remains intact.
- **Verification**: Reviewed source preservation of all hydration/parsing/financial/map logic, selector/cascade/timing/quiet-mode/refresh/removal paths, focused diff, whitespace, candidate equality, tracked hashes/status. Manually inspected a source-derived standalone HTML preview of construction and completed/performance presentation using demonstration data. No build/test/compiler, live order action, generated refresh, deployment or commit. Evidence: `.artifacts/planning/order-panel-construction/` in the attached chat worktree.

## STARTUP-HIGHLIGHTED-ADDITIONS-001 — Preserve original startup and add transparent rails

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff and isolated desktop/narrow previews reviewed. Builds/tests and live App rendering unverified.
- **Scope/IDs**: main.html presentation, Work startup markup/theme, existing UI/PWA resource boundary; SWWEB-001/002/003 and PWA-001/002/003.
- **Implementation**: Viewed the supplied local recording and restored original blue counter-rotating orbits/logo/drifting background, plus the original Work ring/card/checks. Adds only transparent top identifier/bracket and bottom actual progress/footer/bracket per orange highlights. Removes replacement side wings and extra browser-loader center titles, adds no scan, and uses responsive sizing. Current real progress/error/early-event/removal/readiness/completion logic and separate order construction are preserved. Quiet modes stop browser rings/background pseudo-elements and retain existing Work suppression.
- **Verification**: Original animation-rule comparison, unchanged nonpresentation/source/bootstrap contracts, focused diff, whitespace, candidate equality, tracked hashes/status. Manual isolated desktop/360px previews; computed added-section colors transparent with no shadow/filter; performance mode stops orbit and background animations. No build/test/compiler, live App action, generated refresh, deployment or commit. Evidence: `.artifacts/planning/startup-highlighted-additions/` in the attached chat worktree.

## MAIN-STARTUP-90VW-001 — Widen only the initial browser startup

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only, builds/tests and live rendering unverified.
- **Scope/IDs**: main.html startup composition width and owning PWA facts; PWA-003.
- **Implementation**: The startup stage uses 90vw with no flex shrinking and centered 5vw gutters; removed fixed wrapper horizontal padding. The original ring sizes/proportions/cycles, transparent bands, callbacks and all Work/order presentation remain unchanged.
- **Verification**: Reviewed the two CSS declarations, full source preservation comparison, task-relative whitespace, guarded candidate application, tracked hashes/status. No build/test/compiler, generated refresh, deployment or commit. Evidence: `.artifacts/planning/main-startup-90vw/` in the attached chat worktree.

## WORK-STARTUP-BLUE-SIDE-FRAMES-001 — Add glowing blue system startup side frames

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff and isolated presentation reviewed. Builds/tests and live App rendering unverified.
- **Scope/IDs**: Work startup decorative markup and scoped theme; SWWEB-001/002/003.
- **Implementation**: One noninteractive decoration supplies two angled side frames with bright cyan-blue edges, soft glow, transparent fills and faint technical lines. Existing startupRoot removal expands them behind the central assembly; narrow viewports (<=900px) hide them. Central ring/card, header/footer, real status/progress lifecycle and existing quiet-mode overlay suppression are preserved. main.html and order construction unchanged.
- **Verification**: Manually reviewed source-derived desktop preview and computed transparent pane/blue edge/glow styles, source preservation comparisons, selector/builder/lifecycle/quiet-mode review, focused diff, whitespace, guarded application, candidate equality and tracked hashes/status. No build/test/compiler, actual sign-in/startup, generated refresh, deployment or commit. Evidence: `.artifacts/planning/work-startup-blue-side-frames/` in the attached chat worktree.

## STARTUP-BLUE-BAR-VERSION-FINISH-001 — Match startup progress and verify orange versions

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only, live rendering/builds/tests unverified.
- **Scope/IDs**: Work footer progress theme, HTML shine quiet-mode selectors and owning UI/PWA facts; SWWEB-001/002/003, PWA-003.
- **Implementation**: Preserved the already-added orange version labels in both views; HTML v0.90.30 matches current SkylineWeb beta 0.90.30, and Work computes its label from that runtime value. Work footer now shares the HTML blue gradient/glow/shine treatment. Both shine pseudo-elements stop in quiet modes. Current user HUD/backdrop/spacing, real progress, order construction and callbacks remain unchanged.
- **Verification**: Reviewed existing version bindings, theme/source preservation, explicit pseudo-element suppression, focused diff/whitespace, guarded application, candidate equality and tracked hashes/status. No build/test/compiler, generated refresh, deployment or commit. Evidence: `.artifacts/planning/startup-blue-bar-version-finish/` in the attached chat worktree.

## MAIN-STARTUP-BANDS-QUICK-FADE-001 — Fade HTML startup bands at full width

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only, live rendering/builds/tests unverified.
- **Scope/IDs**: main.html band-entry CSS and owning PWA facts; PWA-003.
- **Implementation**: Replaces the 650ms scale/opacity entry with a 180ms opacity-only fade from 0 to 1. Bands remain at the existing 90vw stage width throughout. Static bracket shape, rings/background, progress/version, quiet modes and Work/order views unchanged.
- **Verification**: Exact source preservation outside the two CSS replacements, focused diff, whitespace, guarded apply, candidate equality and tracked hashes/status. No build/test/compiler, generated refresh, deployment or commit. Evidence: `.artifacts/planning/main-startup-bands-quick-fade/` in the attached chat worktree.

## MAIN-STARTUP-BANDS-LONGER-FADE-001 — Lengthen the HTML band fade

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only, builds/tests/live rendering unverified.
- **Implementation**: Changes only main.html band-entry duration from 180ms to 600ms. Existing opacity-only keyframes, 90vw width, quiet-mode/readiness and Work/order behavior unchanged. PWA-003.
- **Verification**: Exact source preservation outside duration, focused diff/whitespace, guarded application, candidate equality and tracked hashes/status. No builds/tests/compiler, generated refresh, deployment or commit. Evidence: `.artifacts/planning/main-startup-bands-longer-fade/` in the attached chat worktree.

## MAIN-STARTUP-BANDS-1000MS-001 — Preview one-second band fade

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only.
- **Change**: User-requested main.html band fade duration 600ms -> 1000ms; opacity-only effect and 90vw width preserved. PWA-003. All other source behavior unchanged.
- **Verification**: Exact preservation outside duration, reviewed diff/whitespace, guarded application, candidate equality and tracked hashes/status. No build/test/compiler, generated output, deployment or commit. Evidence: `.artifacts/planning/main-startup-bands-1000ms/` in the attached chat worktree.

## MAIN-STARTUP-BANDS-1500MS-001 — Preview 1.5-second band fade

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only.
- **Change**: User-requested main.html band fade duration 1000ms -> 1500ms; opacity-only effect and 90vw width retained. PWA-003. Other animations/loading behavior unchanged.
- **Verification**: Exact source preservation outside duration, reviewed diff/whitespace, guarded application, candidate equality and tracked hashes/status. No build/test/compiler, live rendering, generated refresh, deployment or commit. Evidence: `.artifacts/planning/main-startup-bands-1500ms/` in the attached chat worktree.

## WORK-OUTER-HUD-MORE-TRANSPARENT-001 — Soften the outer Work startup animation

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only.
- **Change**: Only Work startupSideFrames steady opacity 0.25 -> 0.12 (88% transparent). Starting opacity, timing, geometry, center/backdrop/progress/version and main.html/order unchanged. SWWEB-001/002/003.
- **Verification**: Exact source preservation outside opacity/comment, focused diff/whitespace, guarded apply, candidate equality and tracked hashes/status, including unchanged main.html. No build/test/compiler, live rendering, generated refresh, deployment or commit. Evidence: `.artifacts/planning/work-outer-hud-more-transparent/` in the attached chat worktree.

## WORK-OUTER-HUD-50-OPACITY-001 — Set outer Work animation to 50% opacity

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only.
- **Change**: Work startupSideFrames steady opacity 0.12 -> 0.50. Starting opacity, geometry/timing, central UI and frozen main.html unchanged. SWWEB-001/002/003.
- **Verification**: Exact source preservation outside opacity/comment, focused diff/whitespace, guarded application, candidate equality and tracked hashes/status, including main.html unchanged. No build/test/compiler, live rendering, generated refresh, deployment or commit. Evidence: `.artifacts/planning/work-outer-hud-50-opacity/` in the attached chat worktree.

## WORK-OUTER-HUD-5-OPACITY-001 — Set outer Work animation to 5% opacity

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only.
- **Change**: Work startupSideFrames steady opacity 0.50 -> 0.05. Starting opacity, geometry/timing, central UI and frozen main.html unchanged. SWWEB-001/002/003.
- **Verification**: Exact source preservation outside opacity/comment, focused diff/whitespace, guarded application, candidate equality and tracked hashes/status, including main.html unchanged. No build/test/compiler, live rendering, generated refresh, deployment or commit. Evidence: `.artifacts/planning/work-outer-hud-5-opacity/` in the attached chat worktree.

## WORK-OUTER-HUD-7-OPACITY-001 — Set outer Work animation to 7% opacity

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only.
- **Change**: Work startupSideFrames steady opacity 0.05 -> 0.07. Starting opacity, geometry/timing, central UI and frozen main.html unchanged. SWWEB-001/002/003.
- **Verification**: Exact source preservation outside opacity/comment, focused diff/whitespace, guarded application, candidate equality and tracked hashes/status, including main.html unchanged. No build/test/compiler, live rendering, generated refresh, deployment or commit. Evidence: `.artifacts/planning/work-outer-hud-7-opacity/` in the attached chat worktree.

## WORK-OUTER-HUD-10-OPACITY-001 — Set outer Work animation to 10% opacity

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only.
- **Change**: Work startupSideFrames steady opacity 0.07 -> 0.10. Starting opacity, geometry/timing, central UI and frozen main.html unchanged. SWWEB-001/002/003.
- **Verification**: Exact source preservation outside opacity/comment, focused diff/whitespace, guarded application, candidate equality and tracked hashes/status, including main.html unchanged. No build/test/compiler, live rendering, generated refresh, deployment or commit. Evidence: `.artifacts/planning/work-outer-hud-10-opacity/` in the attached chat worktree.

## ORDER-PASTEL-STATUS-BORDERS-001 — Use pastel status colors for order outlines

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff and isolated CSS presentation reviewed. Builds/tests and live Swift/WASM behavior unverified.
- **Scope/IDs**: AccoutOverview presentation binding and scoped OrderView border theme; SWWEB-001/002/003.
- **Implementation**: Existing orderStatus supplies the current color through an initial CSS variable assignment and one weak listener (existing teardown clears state listeners). The theme mixes 62% of that status color with 38% white for one-pixel folio/equipment/combined notes-files/charges/summary/outcome outlines. A final scoped rule overrides legacy borders, including the notes-files border:0. Existing inner inputs, text/surfaces, construction animation, data/status mutation, permissions and calculations remain unchanged; no new palette or server authority. main.html and Work startup unchanged.
- **Verification**: Source-derived standalone presentation using all nine existing status hues; manually inspected pending gold, active blue and finalized green, matching computed outline colors and one-pixel width. Reviewed binding/load/status/reset/teardown flows, source preservation, selector cascade, focused diff/whitespace, guarded apply, candidate equality and tracked hashes/status. No build/test/compiler, actual order/status action, generated refresh, deployment or commit. Evidence: `.artifacts/planning/order-pastel-status-borders/` in the attached chat worktree.

## ORDER-STATUS-BORDERS-INTERFACE-TONE-001 — Blend status borders with the interface palette

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff and isolated presentation reviewed, live App/builds/tests unverified.
- **Change**: Keeps the existing status hue at 62%, replacing 38% white with the existing theme blue-gray --tc-order-muted. Highlighted outlines retain one-pixel weight and live status binding; inner controls/business logic, frozen main.html and Work/order animations unchanged. SWWEB-001/002/003.
- **Verification**: Exact source preservation outside the one color expression, focused diff/whitespace, isolated CSS preview, guarded application, candidate equality and tracked hashes/status. No build/test/compiler, actual order action, generated refresh, deployment or commit. Evidence: `.artifacts/planning/order-status-borders-interface-tone/` in the attached chat worktree.

## ORDER-STATUS-BORDERS-SUBTLE-001 — Reduce distracting status-outline contrast

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff and isolated presentation reviewed, live App/builds/tests unverified.
- **Change**: One theme expression now uses 20% existing status hue plus 80% existing faint divider color (--tc-order-border-soft); current alpha combines to 36%. One-pixel weight, live binding and targeted surfaces retained. Inner controls/business logic and frozen startup views unchanged. SWWEB-001/002/003.
- **Verification**: Exact source preservation outside expression, focused diff/whitespace, isolated CSS preview, guarded application, candidate equality and tracked hashes/status. No build/test/compiler, real order action, generated refresh, deployment or commit. Evidence: `.artifacts/planning/order-status-borders-subtle/` in the attached chat worktree.

## ORDER-STATUS-BORDERS-SLIGHT-HIGHLIGHT-001 — Slightly emphasize the subtle status outlines

- **Date**: 2026-10-20
- **Status**: Implemented; source/diff audit only, live rendering/builds/tests unverified.
- **Change**: Border color mix 20% status/80% faint divider -> 28% status/72% faint divider. Combined alpha increases modestly from 36% to 42.4%; existing 1px thickness, live status binding and all other UI/behavior retained. SWWEB-001/002/003.
- **Verification**: Exact preservation outside one expression, reviewed diff/whitespace, guarded application, candidate equality and tracked hashes/status. main.html/Work unchanged. No build/test/compiler, real order action, generated refresh, deployment or commit. Evidence: `.artifacts/planning/order-status-borders-slight-highlight/` in the attached chat worktree.

## VENDOR-FAVORITES-001 — Vendor favorites (2026-10-20)

- Added shared/persisted false-default favorite, create/edit handling, tenant-scoped setFavoriteVendor contract/route/client and vendor-search stars.
- Preserved favorite through all Quick/Min projections and four fiscal response copies; finished the existing favorites list filter.
- Source/contract/migration/diff review completed. Builds/tests, database SQL and live browser/server requests were not run; no commit created.
- Plan and audit: SkylineServer `.artifacts/planning/vendor-favorites/`.


## DATA-FOLIO-OBJECT-TYPE-001 — Folio object classification (2026-10-23)

- Added shared equipment/assetItem CustFolioObjectsType and required protocol/full/table type after modifiedAt. Concrete constructors and legacy Swift JSON default equipment; explicit assetItem survives table/transport conversions, server creation normalization and all five equipment SELECT projections. TCFireSignal inherits the shared field through existing equipment payloads.
- Browser/native status and finalization DTO copies preserve classification. Four PWA contract-key helpers handle the new EquipmentObject.CodingKeys.type. Preserved the concurrent user edit's formatting while correcting its invalid typed enum case and adding the actual typed property.
- Version3 scan confirmed no separate equipment entity. Added optional/defaulted FolioTable equipmentTypes JSON, CoreData.Order save/read/default lookup methods, and order-cache persistence. Created version3FolioObjectTypes.xcdatamodel and selected it in both Xcode project/current-version metadata; the previous model is retained byte-for-byte. Existing automatic/inferred migration flags remain enabled.
- Updated Android shared/Kotlin mirror declarations with enum and constructor-default classification. No unrelated UI, dependency, order FolioTypes or business workflow changes.
- Registered the global enum migration; existing tenants use SkylineServer Scripts/Database/AddCustFolioObjectsType.sql after that enum migration and before new queries. No SQL or Core Data store migration executed.
- Source/decoder/constructor/projection/copy/default and baseline-relative diff review completed; new model XML and plist/project lint passed, and all git indexes remain unchanged. No tests added/run, builds, Swift/Kotlin compiler, momc, live endpoint/database/device execution, staging or commits. Existing user work preserved.
- Coordinated evidence: SkylineServer .artifacts/planning/folio-object-types/PLAN.md, change.diff and AUDIT.md.


## DATA-FOLIO-OBJECT-REL-ID-001 — Optional folio object relation (2026-10-23)

- Synchronized optional UUID relId after type across shared protocol/full/table/list and current/deprecated creation DTOs. Preserved the user-added protocol/EquipmentObject fields, immutable creation fields and initializer ordering. Concrete defaults and missing/null Swift payloads use nil.
- Added new-table nullable UUID storage, tenant-qualified manual Scripts/Database/AddCustFolioObjectsRelId.sql, table conversion, incoming create normalization/legacy conversions and all five equipment projections. TCFireSignal inherits relId through its existing shared request/response types.
- PWA equipment copies and all four contract-key helpers, two native finalization copies and five Kotlin counterparts retain the relation. Kotlin's trailing nullable default preserves existing positional callers.
- Version3 adds only optional empty-map equipmentRelIds in version3FolioObjectRelations.xcdatamodel, selects it in both model/project metadata and retains both previous versions. CoreData.Order initializes/preserves relation maps, saves type/relation metadata together from all three order cache update sites and provides UUID-map/optional lookup readers.
- Source/decoder/constructor/copy/projection/SQL/default review, additive XML model comparison, plist/project lint and baseline-relative diff/status/index checks completed. No builds/tests/compilers, SQL/Core Data store migration, device/server execution, staging or commits. Existing tenant column rollout remains manual before deployment.
- Coordinated plan, original snapshots, exact change diff and audit: SkylineServer .artifacts/planning/folio-object-rel-id/.

## PWA-ASSET-SERVICE-LINKS-001 — Trip picker excludes assigned assets (2026-10-23)

- CreateTripView filters assets with non-null `serviceTrip` or `serviceOrder` and rechecks those fields when a result is selected, covering stale search results. Server-side locked validation provides the authoritative check.
- Source reviewed; no build, tests, or browser session were run. Evidence: SkylineServer `.artifacts/planning/asset-service-links/AUDIT.md`.

## PWA-FILE-KARDEX-001 — Shared order-file Kardex metadata (2026-10-23)

- PWASkyline's `CustOrderLoadFolioFiles` values inherit optional `kardexId` from TCFundamentals. No local file DTO or copy path exists; the shared response is passed through the existing order file cache. Its package manifest resolves TCFundamentals from remote `main`, so clients receive the field after the shared change reaches that branch and the dependency is refreshed.
- Source/contract reviewed; builds, tests, and browser runtime were not run. Evidence: SkylineServer `.artifacts/planning/cust-files-kardex-id/AUDIT.md`.


## PWA-ORDER-FILE-ITEM-ASSOCIATION-001 — Link order media to a sole folio object (2026-10-23)

- OrderView includes `CustFolioObjects.id` as `itemId` for direct uploads and order-message camera requests only when exactly one equipment or asset-item record is linked. Zero/multiple records retain nil.
- The request field is source-compatible and optional. TCFireSignal carries it in `RequestMobileCamaraRequst`, and TCFundamentals carries it in `APNSNotificationPayload`; PWASkyline uses remote-main shared dependencies, so the shared changes must reach those branches before dependency refresh/build.
- Static call-chain and diff review completed. No build, tests, browser/device session, staging, or commit. Evidence: `.artifacts/planning/order-file-equipment-link/AUDIT.md`.

## TRIP-STORE-WAREHOUSE-MATCH-001 — Equivalent trip-origin labels (2026-10-29)

- Approved scope/IDs: `SearchComertialAsset.swift`, `TripControler+CreateTripView.swift`, companion SkylineServer initial origin validation and architecture documentation; API-001, API-002.
- Combined store/warehouse picker matching for the same physical UUID and owning account. A shared private origin helper applies the same label tolerance to prefiltering and final selection. Subaccount type/UUID matching, expected status, service reservations and duplicate-selection rejection remain enforced.
- Preserved the user's AddLocation warehouse-label correction and other work. Architecture documentation records the matching rule; no request/response, enum, dependency, schema or movement-history format changed.
- Source/call-chain and baseline-relative diff review completed. Scoped `git diff --check` passed; six unrelated pre-existing PWA files remain byte-for-byte unchanged. Builds/tests and browser/server execution were not run because repository guidance requires separate confirmation. No staging or commit.

## API-ORDER-CURRENT-REPORT-001 — Current order report (2026-10-30)

- SkylineServer processes `OrderReportTypes.current` without date bounds and returns one `StoreCurrentPayload` per active store matching the optional selection. Each response mirrors the loadFolios order/transfer/delegate/route buckets and adds collection items; loadFolios itself is unchanged.
- PWASkyline displays per-store counts and order rows, and downloads a separate summary/detail CSV for each store. Static source and response-flow audit plus scoped diff checks completed; no build/tests were run under repository verification rules. No staging or commit.

## PWA-CURRENT-REPORT-PRESENTATION-001 — Current report status sections (2026-10-31)

- Approved scope/IDs: current-report presentation and CSV in OrderProcessing, source map and UI architecture; `SWWEB-001`, `SWWEB-002`, `SWWEB-003`.
- Kept per-store sections, replaced stacked counts with a horizontal table, and highlighted a unique folio total across order groups, excluding delegate/route metadata. Nonempty status groups have separate tables and count headings with consistent columns; removed the redundant Grupo column. The store CSV mirrors the summary/total and grouped sections with quoted values.
- Source and task-relative diff review plus scoped `git diff --check` passed. All eight unrelated pre-existing modified files and other report functions were preserved byte-for-byte. No build/tests, live browser validation, staging or commit; the user will validate manually under the existing verification instruction.

## ASSET-LAST-COMMENT-001 — Asset latest condition and event comments (2026-11-05)

- User-approved scope: shared asset protocol/value/table and inventory projection, creation and trip contracts, server creation/trip/order/retirement event writers, Skyline/Repare/native registration/detail/order flows, and supporting docs. Added lastComment immediately before status, empty-string legacy JSON compatibility and fresh-table default; existing tenant SQL is provided separately and is not executed or registered as an automatic upgrade.
- Per-item receiving comments persist in initial asset state and Kardex-linked notes. Nonempty trip event/update comments, order work descriptions, saved equipment resolutions at close, and retirement reasons replace the latest value and remain in the corresponding event note. The user explicitly chose to keep the previous value when no new comment is supplied. Delivered trip assets are excluded from later comment-only updates. All three apps collect receiving comments, show the latest value and prefill service-order descriptions; batch drafts preserve each unit's comment. Native Add Comment uses the current-status trip comment path.
- Source/contract and focused diff review completed. Scoped whitespace checks and preservation audits are recorded in /private/tmp/asset-lastcomment-20261105. No build/tests, live app/API/database execution, dependency refresh, staging or commit. Shared revisions and the user-run tenant ALTER are required before deployment.

## SELECT-CALENDAR-TIMEZONE-001 — Interpret callback time in Monterrey (2026-12-13)

- `SelectCalendarDate.swift` uses the existing shared business calendar for callback date construction, preserving the user's removal of the manual six-hour timestamp addition and the callback contract. IDs: SWWEB-001, SWWEB-003; no architecture boundary change.
- User-approved standalone Swift checks extracted the production conversion and installed calendar property: six epoch/round-trip fixtures passed under UTC, America/Los_Angeles and America/Monterrey, including midnight, year rollover, leap day and historical daylight-saving time. The UTC negative control reproduced the old six-hour error.
- Source/diff/whitespace and tracked-file preservation audited. Full App build and live browser validation were not run. Evidence: `.artifacts/planning/select-calendar-callback-2026-12-13/`.
- Date-selection follow-up: replaced zero-based month rollover with calendar-month addition and normalized extraction. Today, saved stamps, labels and weekday layout now share the callback's Monterrey calendar; each grid's callbacks capture its displayed year/month. Malformed/out-of-range saved stamps fall back to business today. Extracted production initialization/navigation/grid/weekday/callback checks passed 141 assertions in each of the same three host zones, including the exact December 17, 2026 stamp/instant, forward/back year transitions and retained December selection after navigation to February. Focused source/diff/whitespace and preservation audits passed; App build/live browser remain unverified. Evidence: `.artifacts/planning/select-calendar-selection-2026-12-13/`.

## INVENTORY-QUANTITY-GUARDS-001 — Reject invalid inventory quantities

- Implemented 2026-11-13: server validates each item's positive quantity before duplicate synthesis, checks integer-addition overflow, and validates the full generator batch before any query/generation. PWA requires positive integer input and blocks empty/nonpositive manual-inventory submissions through the shared wrapper, retaining existing callback error presentation. Shared payloads and valid inventory behavior remain unchanged. Prior diagnostic logging preserved.
- User-authorized verification: extracted production synthesis and generator-preflight regression fixtures pass for zero/negative quantities, mixed valid/invalid duplicates, overflow, valid duplicate totals, empty ID/serial arrays and integer-only input. PWASkyline App target build passes. SkylineServer build fails compiling unrelated Rewards+PayWithPoints.swift; follow-up capture is blocked by compiler module-cache permissions. Full server compile remains unverified. Scoped whitespace/diff/status audited; existing unrelated PWA audit edits preserved. No commit or production deployment. Evidence: SkylineServer `.artifacts/planning/inventory-quantity-guardrails/`.
