# Modules

Current verified module and source structure for PWASkyline.

## Swift Package

- Package name: `Tierra Cero | Skyline2.0`.
- Platform declaration: macOS 11 or newer for package tooling.
- Products:
  - `App` executable.
  - `Service` executable.

## App Target

`Sources/App` contains the Swift Web browser application.

### Core Entry and Configuration

- `App.swift` — `@main` app class, lifecycle hooks, route declarations, style activation.
- `SkylineWeb.swift` — app version, API mode, global runtime variables, caches, and session-related globals.

### Feature Areas

- Personal notification preferences live in `Snippits/CustTaskAuthorizationView.swift`; seven typed push frequencies save through the existing `API/CustEndpoint/Cust+NotificationsSaveSettings.swift` wrapper. Communication profile recipient controls use the same seven business-event categories.

- `API/` — typed client wrappers for auth, customer, order (including charge/payment deletion approval), account, subaccount (create/load/search/update), fiscal, POC, including product-activity and Fast and Furious audit reports, route, mail, social/theme, rewards, and WebSocket API endpoints.
- `Websocket/` — real-time message handlers for chat, auth requests, mobile camera/scanner/OCR, async file/image jobs, social notifications, order/status updates, and connection lifecycle.
- `ViewControlers/` — page controllers and top-level page flows.
- `Snippits/` — reusable UI components and feature views, including Product Manager audit report presentations, order report delivery tables and CSV exports, order charge/payment deletion approval and refresh, velocity scoring, the dedicated Trip location and account-aware merchandise pickers, preloaded commercial-asset selection through `SearchComertialAsset`, parent-scoped subaccount creation/editing through `ManageSubCustomerAccountView`, and store-address confirmation through `ConfirmAdddressLocationView`.
- `Styles/` — Swift Web CSS style declarations.
- `Snippits/MapView.swift` — reusable coordinate map modal opened by asset-item Kardex map icons; reuses the independent MapKit preview helper and destroys its own map on dismissal.
- `Snippits/CustAssetsView/CustAssets+AssetItemView.swift` — asset-unit editor, notes, Kardex cards and current-plus-nine unique location history; owns the map controller bundled through `Snippits/CustAssetsView/CustAssets+AssetItemMapBridge.swift` and shares the first history page with the Kardex tab.
- `Snippits/CustAssetsView/CustAssetItemCreateOrder.swift` — confirms an asset-linked service order at the unit's physical internal store/warehouse, with work description and optional service charge; the detail view refreshes its item and opens the order after creation.
- `Snippits/QuickMessageObject.swift` — shared account and asset note-row presentation; full asset notes adapt to the existing quick model, with priority controls disabled by the read-only asset callers.
- Trip status confirmation is owned by `Snippits/TripControler/ConfirmTripStatusUpdate.swift`; the beta detail view presents it, and `Snippits/MediaViewer.swift` previews its merchandise image galleries. The beta detail submits its status/comment/media through `API/CustComertialTripsEndpoint/CustComertialTrips+ChangeTripStatus.swift` and updates its status and the parent list only after API success. The same popup has a one-asset delivery mode for multi-item trips, submitted through `API/CustComertialTripsEndpoint/CustComertialTrips+DeliverAssetItem.swift`; confirmed `deliverd` state and returned status drive row markers and trip auto-completion.
- `Functions/`, `Extentions/`, `Enums/`, `Structurs/`, `VirtualControlers/` — shared app helpers and runtime support. Error diagnostics are owned by `ErrorReportingControler`, its record/context types, the centralized POST transport, and the API decoding helper.

## Service Target

`Sources/Service` contains the Swift service-worker executable and copied resource trees.

- `main.swift` calls the package's synchronous `Service.main()` bootstrap in WASM and awaits its native bootstrap for manifest extraction; worker startup executes on `WebWorkerActor`.
- `Service.swift` defines the PWA manifest and service-worker lifecycle hooks.
- `css/`, `js/`, `images/`, and `skyline/` are copied resources.

## WebSources

`WebSources` contains JavaScript/WASI/webpack support for Swift WebAssembly output.

- `app.js` and `serviceWorker.js` are entry bootstraps.
- `errorReportingIndexedDB.js` exposes the App-only callback bridge for persistent diagnostic records.
- `wasi/` contains runtime bridge helpers.
- `webpack.config.js` emits target-specific JavaScript bundles.

## Public Output Trees

- `DevPublic` is the development public output.
- `DistPublic` is the distribution public output.

These directories should usually be treated as generated/deployable outputs, not primary source authority.

## Active Dependencies

- `tierracero/web` on `master`, with an optional local checkout selected by `TIERRACERO_WEB_PACKAGE_PATH`.
- Tierra Cero private packages: `TCFundamentals`, `TCFireSignal`, `MapKitCore`, `TCSocialCore`, `TaecelAPICore`, `LanguagePack`, `WaWebAPICore`, `SkylineDocumentationCore`.
- WebSources dev dependencies include webpack, JavaScriptKit local checkout bridge, and Wasmer WASI packages.

## Container Build Tools

The `.devcontainer/Dockerfile` installs the `.devcontainer/wasm-opt` wrapper so SwiftStream release optimization accepts Swift 6's nontrapping float-to-int instructions. The PWA architecture chunk owns this compatibility requirement.

## Vendor Favorites

Vendor create/edit and vendor-search snippets consume the shared favorite field. The favorite button uses `API.custAPIV1.setFavoriteVendor(vendorId:favorite:)`; stars change only after success and duplicate submissions are blocked per vendor. `CatchControler` owns an in-memory favorite-vendor cache for the current user; `SearchVendorView` reads it after its first successful `getVendors(.favorites)` load. Successful star changes and create/edit saves add or remove records from the cache, and logout clears it. The listing wrapper accepts `GetVendorsType` with all as default. Source review completed; build/browser verification remains unrun.

## SOC favorites

Service Manager rows save favorite changes through custSOC.isFavorite. Successful toggles, creates and edits refresh socsfaves and socsgeneral without restarting the workspace.

## Service order subcategory picker

Service tag settings can require the primary ID, enabled text fields and enabled selectors. PWASkyline uses the shared `ConfigServiceTags.missingRequiredField` validation before equipment submission. Selector answers retain their option keys. Notes and printouts use the optional response text with the button label as fallback.

Startup stores the category and subcategory records from `sincCustConfig` in `CatchControler` for the signed-in user. System Settings refreshes the cache from confirmed responses. Logout clears it. Opening equipment uses only the cache.

In `StartServiceOrder`, `defaultEquipmentPanel()` uses startup service tags for classic mode and before selection. `dynamicEquipmentPanel(_:)` uses the selected active record. Switching subcategories preserves the primary identifier and description and resets category-specific answers, including PIN and pattern. The primary equipment’s service tags control the order image (none, PIN pattern, or location). The point-of-sale image remains a store setting.

`ServiceOrderSubcategoryFields` filters active choices and handles selection. `ServiceOrderSubcategoryPicker` uses four columns in a 900px fit-content popup for up to 12 choices, four columns in a semi-full popup for 13–20 choices, and five columns in a full popup for 21 or more choices.

## Charge selector

Start Service Order and Order View use `configStoreProcessing.orderPricePickerMode` to open the manual form or the catalog. In the catalog, product selection opens confirmation with the public price before adding a row. Confirmed products and services stay local until Agregar cargos. Removing a product releases its selected inventory IDs.

The charge form opens SelectPriceView for service pricing. It returns a selected or approved price in cents.
