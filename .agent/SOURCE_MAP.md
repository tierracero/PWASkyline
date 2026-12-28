# Source Map

Repository file map for PWASkyline.

## Package and Build Metadata

| Path | Description |
|---|---|
| `Package.swift` | Swift Package manifest; defines `App` and `Service` executables and dependencies. |
| `Package.resolved` | Dependency-resolution lockfile. Edit only in dependency-change tasks. |
| `.devcontainer/` | Container development environment metadata. |
| `.devcontainer/wasm-opt` | Optimizer wrapper installed by the Dockerfile to enable nontrapping float-to-int instructions emitted by Swift 6. |
| `.vscode/` | Editor launch/settings metadata. |

## App Target Source

| Path | Description |
|---|---|
| `Sources/App/App.swift` | `@main` Swift Web app lifecycle, service-worker registration, route table, and theme switching. |
| `Sources/App/SkylineWeb.swift` | Project version, environment flags, global app/session/cache variables. |
| `Sources/App/API/` | Client API wrapper namespaces and endpoint files. |
| `Sources/App/API/CustComertialTripsEndpoint/CustComertialTrips+GetTrip.swift` | Typed trip detail POST wrapper accepting `HybridIdentifier` for UUID or folio lookup and decoding the shared response. |
| `Sources/App/API/CustComertialTripsEndpoint/CustComertialTrips+ChangeTripStatus.swift` | Typed trip status update POST wrapper accepting status, comment and per-merchandise media. |
| `Sources/App/API/CustComertialTripsEndpoint/CustComertialTrips+DeliverAssetItem.swift` | Typed per-asset delivery POST wrapper using the shared delivery request/response, optional comment/evidence and destination classification IDs. |
| `Sources/App/API/CustAssetsEndpoint/CustAssets+GetAssetsSection.swift` | Typed `getAssetsSection` POST wrapper retrieving store-scoped asset sections and subsections for single or batch asset-item entry. |
| `Sources/App/API/CustSubAcctEndpoint/` | Shared subaccount create/load/update POST wrappers and account-scoped GET search exposed as `API.custSubAcctV1`. |
| `Sources/App/API/CustOrderEndpoint/CustOrder+RemoveChargeCTAM.swift`, `CustOrder+RemovePaymentCTAM.swift` | Typed order charge/payment deletion approval request wrappers. |
| `Sources/App/API/CustPOCEndpoint/CustPOC+AuditProductActivity.swift` | Typed client wrapper for the product creation, edit, image, and duplicate audit report. |
| `Sources/App/API/CustPOCEndpoint/CustPOC+AuditsVT.swift` | Typed client wrapper for the Fast and Furious product velocity report. |
| `Sources/App/Websocket/` | WebSocket type and message/event handlers. |
| `Sources/App/ViewControlers/` | Page controllers for app, login, work, hotline, splash, and unavailable-service flows. |
| `Sources/App/VirtualControlers/` | Shared non-visual controllers/caches, including centralized error-report lifecycle, IndexedDB bridge ownership, and browser speech-recognition callback/target routing. |
| `Sources/App/Pages/` | Swift Web page definitions. |
| `Sources/App/Snippits/` | Reusable UI snippets, forms, panels, print engines, and feature views. |
| `Sources/App/Snippits/StartServiceOrder.swift` | New service order form with header rewards and card enrollment. Read-only action summaries follow the charges added manually or confirmed in the selector. |
| `Sources/App/Snippits/ServiceOrderSubcategoryPicker.swift` | Subcategory popup opened by `ServiceOrderSubcategoryFields` in `StartServiceOrderEquipmentView.swift`. |
| `Sources/App/Snippits/CustTaskAuthorizationView.swift` | Task inbox and personal settings popup, including existing PWA reminder controls and seven device-push frequency selectors |
| `Sources/App/Snippits/CustTaskAuthRequestWaitView.swift`, `OrderView/OrderView.swift` | Approval waiting view and order charge/payment deletion permission checks; approved removals reload the order. |
| `Sources/App/Snippits/AddChargeFormView.swift`, `AddServiceFormView.swift`, `BudgetSOCView.swift`, `ConfirmProductView.swift`, `ConfirmProductViewNew.swift` | Price override entry points; each uses its caller-provided order, sale, or inventory-merma authorization context. |
| `Sources/App/Snippits/CreateNewCustomerDataView.swift` | Customer creation forms using crystal surfaces, TierraCeroCustomUI headers/controls, and the existing verification flow. |
| `Sources/App/Snippits/ManageSubCustomerAccountView.swift` | Parent-account-scoped subaccount creation/editing with optional full address/coordinate requirements; edits update then reload the saved `CustSubAcct`. |
| `Sources/App/Snippits/ConfirmAdddressLocationView.swift` | Prefilled store-address confirmation with required postal fields/state/coordinates, address lookup and map preview; preserves loaded store configuration while saving, reloads the store, refreshes caches, and returns it to the Trip picker. |
| `Sources/App/Snippits/SearchSubCustomerView.swift` | Parent-account-scoped subcustomer search/selection, no-result creation, and required-address completion through the subaccount manager. |
| `Sources/App/Snippits/ManualAddressSearch.swift` | Crystal postal-address and coordinate lookup dialogs; returns the selected address or geocoder snapshot to its caller. |
| `Sources/App/Snippits/MapView.swift` | Reusable `MapView(latitude:longitude:)` modal with an independently owned MapKit location marker; asset-item Kardex headers open it from a map icon when event coordinates are valid. |
| `Sources/App/Snippits/CustAssetsView/CustAssets+AssetView.swift`, `CustAssets+AssetInventoryController.swift` | Model inventory text/category selectors, exclusive presentation buckets from actual reservation/custody data, scheduled list/empty rendering and filter listener cleanup. |
| `Sources/App/Snippits/CustAssetsView/CustAssets+AssetItemView.swift`, `CustAssets+AssetItemMapBridge.swift` | Asset-unit map history with a factory bundled in App/WASM: scan ascending Kardex pages, select nine newest unique earlier coordinates plus current, render fading gray markers with black text/borders and an orange connecting line, and own/clean up the map controller. |
| `Sources/App/Snippits/CustAssetsView/CustAssetItemCreateOrder.swift`, `Sources/App/VirtualControlers/CustAssetsAvatarUploader.swift` | Asset service-order confirmation prefilled from lastComment, account/physical-location preflight, service charge selection, and direct-media gating while the item is reserved. |
| `Sources/App/Snippits/TripControler/TripControler+AddLocation.swift` | Dedicated fiscal-location picker; owns origin/destination presentation and location-typed callbacks, including prefilled confirmation and resumption for incomplete store addresses. |
| `Sources/App/Snippits/TripControler/TripControler+AddMerchandise.swift` | Account/origin-aware fiscal-merchandise base picker; preserves selection and creation callbacks. |
| `Sources/App/Snippits/TripControler/ConfirmTripStatusUpdate.swift`, `TripControler+TripViewBeta.swift` | Beta trip status and per-asset delivery actions with a shared crystal confirmation form; validates transitions, comments, linked routes and evidence, marks confirmed deliveries, and refreshes trip/notes after API success. |
| `Sources/App/Snippits/MediaViewer.swift` | Shared image/video viewer with selected-file navigation, bottom thumbnails, optional per-file URL bases and read-only presentation for staged trip evidence. |
| `Sources/App/Snippits/SearchComertialAsset.swift` | Trip commercial-asset picker over preloaded available inventory from a store, warehouse or subaccount origin; locally filters folio, name, serial, and all service card references. |
| `Sources/App/Snippits/ProductManager/Audit/ProductManager+Audit+FastAndFurios.swift` | Ranked product revenue velocity, sales velocity, volume, and weighted score report presentation. |
| `Sources/App/Snippits/Tools/HistorySettings/Tools+HistorySettings+OrderProcessing/Tools+HistorySettings+OrderProcessing+Reports.swift` | Order report UI and CSV exports for current, created, closed, payment, and delivered-equipment sections; current reports show per-store horizontal bucket counts, a unique folio total and separate status tables, mirrored in each store's CSV without date filters. |
| `Sources/App/Styles/` | Swift Web style declarations (`MainStyle`, `SKMainStyle`, `SKLogInStyle`). |
| `Sources/App/TierraCeroCustomUI/` | Scoped Tierra Cero layout controls and feature themes, including the production OrderView presentation and persistent speech-recognition control. |
| `Sources/App/Functions/` | Free functions and browser helpers, including centralized POST transport, authenticated fiscal PDF downloads, and API response decoding instrumentation. |
| `Sources/App/Extentions/` | Project extensions for Web elements and value types. |
| `Sources/App/Extentions/BillingType+SignedAmount.swift` | App-only charge-direction helper for billing-aware balances and displayed subtotals; adjustment negates the supplied amount. |
| `Sources/App/Enums/` | App enums. |
| `Sources/App/Structurs/` | App structs and payload objects. |

## Service Target Source and Resources

| Path | Description |
|---|---|
| `Sources/Service/main.swift` | Service target entry point. |
| `Sources/Service/Service.swift` | Service worker manifest and lifecycle declarations. |
| `Sources/Service/favicon.ico` | Service target favicon resource. |
| `Sources/Service/css/` | Copied CSS resources. |
| `Sources/Service/js/` | Copied JavaScript resources. |
| `Sources/Service/images/` | Copied image resources. |
| `Sources/Service/skyline/` | Skyline static resource tree: CSS, JS, media, document icons, tutorial assets, and the `PWASkylineSpeech` browser bridge. |
| `Sources/Service/skyline/media/workStartupOuterHUD.svg` | Transparent, non-interactive white/cyan HUD frame for the authenticated Work startup overlay only; referenced by `WorkViewControler.startupOverlay`. |
| `Sources/Service/skyline/media/rewards-level-up.png` | Transparent Level Up star used by the new service order rewards button. |

## Web/WASI Bootstrap

| Path | Description |
|---|---|
| `WebSources/app.js` | JavaScript bootstrap for browser app WASM execution. |
| `WebSources/errorReportingIndexedDB.js` | Callback-based IndexedDB persistence, atomic claim, retry-state, and retention bridge exposed as `globalThis.PWASkylineErrorStore`. |
| `WebSources/serviceWorker.js` | JavaScript bootstrap for service worker WASM execution. |
| `WebSources/wasi/` | WASI support scripts and runtime bridge helpers. |
| `WebSources/webpack.config.js` | Webpack configuration for app/service worker entry output. |
| `WebSources/package.json` | Node/webpack dependencies for WebSources. |
| `WebSources/tsconfig.json` | TypeScript configuration. |

## Public Outputs

| Path | Description |
|---|---|
| `DevPublic/` | Development public output tree. Treat as generated/deployable output. |
| `DistPublic/` | Distribution public output tree. Treat as generated/deployable output. |

## Generated / User-Local State

Do not edit unless explicitly scoped:

- `.build/**`
- `.swiftpm/**`
- `WebSources/node_modules/**`
- `.DS_Store`
- `.git/**`

## Agent Governance

| Path | Description |
|---|---|
| `AGENTS.md` | Root agent router and project rules. |
| `.agent/` | Stable agent governance documentation tree. |
| `.artifacts/` | Transient plans, logs, screenshots, patches, and review evidence. |

## Vendor Favorites

- `Sources/App/API/CustEndpoint/Cust+SetFavoriteVendor.swift`: typed shared-contract favorite mutation wrapper.
- `Sources/App/Snippits/VendorFavoriteButton.swift`: reusable server-confirmed star control with shared per-vendor pending state.
- `Sources/App/VirtualControlers/CatchControler.swift`: current-user in-memory cache of favorite vendors, updated after favorite mutations and cleared on logout.
- `SearchVendorView.swift`: create/edit favorite checkbox and search-row stars; all existing entry points reuse this picker.
- `SearchProductVendor.swift` / `SearchProductVendorItem.swift`: vendor stars beside product matches, sharing state across repeated vendor rows.

## SOC favorites

- `Sources/App/API/CustSOCEndpoint/CustSOC+IsFavorite.swift` sends favorite changes and refreshes the two SOC lists from customer configuration.

## Charge selector

- `Sources/App/Snippits/AddChargeFormView.swift` expands its 600 × 330 popup to 800 × 550 when service actions load. The charge fields and actions sit side by side and wrap on narrow screens.

- `Sources/App/Snippits/AddChargeSelectView.swift` provides the catalog and selection panel opened from StartServiceOrder and OrderView in selector mode.

- `Sources/App/Snippits/SelectPriceView.swift` presents service price tiers and custom-price authorization for AddChargeFormView.

## Service tag settings

- The five category and subcategory write functions each have their own `Cust+*.swift` file under `Sources/App/API/CustEndpoint/`. `Sources/App/Snippits/Tools/SystemSettings/Tools+SystemSettings+SeviceTags.swift` owns setup, management and the row editor.
