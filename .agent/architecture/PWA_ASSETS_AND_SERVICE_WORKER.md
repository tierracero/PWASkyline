# PWA Assets and Service Worker

Authoritative rules: `PWA-*`.

## Verified Facts

- `renderSalePrint` in source `skyline/js/main.js` constrains receipt and purchase-order SVG barcodes with iframe-head CSS (`max-width: 100%; height: auto`) because JsBarcode replaces SVG inline styles. Intrinsic aspect ratio/viewBox and encoded values are preserved; browser/physical-printer validation remains pending. Generated resource copies require normal packaging.

- `Sources/Service/Service.swift` defines the service worker manifest and lifecycle callbacks.
- `Package.swift` copies `favicon.ico`, `skyline`, `tutorial`, `images`, `js`, and `css` resources for the `Service` target.
- `WebSources` contains JS/WASI/webpack bootstrap files.
- Browser startup uses synchronous package entry points with `WebRuntime.installEventLoop()`. In the `web` package, the current WASI 6.3 runtime registers a JavaScript-backed executor factory; JavaScriptKit 0.17's old main-executor hook alone does not schedule MainActor tasks with this SDK. Service/main.swift uses the synchronous entry in WASM and awaits the native entry for manifest extraction. This preserves the browser reactor instead of completing Swift async-main via proc_exit(0).
- Native `App --index` collects index/styles and invokes launch callbacks without a JavaScript realm. App's browser-startup callback is scoped to `arch(wasm32)` so visual-performance persistence, browser session setup and loader removal do not invoke JavaScriptKit during native index extraction.
- The development-container Dockerfile installs `.devcontainer/wasm-opt` over the base image's optimizer command and retains the original executable at `/usr/local/libexec/wasm-opt`. The wrapper enables nontrapping float-to-int instructions (`trunc_sat`) emitted by Swift 6 while forwarding SwiftStream's other arguments. The supplied release failure occurred after successful Swift compilation because SwiftStream's optimizer command enabled bulk memory and sign extension but omitted this feature.
- `WebSources/main.html` owns the initial logo-ring/background animation and transparent header/footer startup additions. Its transparent top/bottom bands enter with a 1500ms opacity-only fade, without scaling. Its centered startup stage spans 90vw with 5vw side gutters; the central rings retain their existing dimensions and proportions. Existing WASM events drive its scoped progress/failure labels, with DOM-ready replay for early events; quiet-mode CSS stops both rings and background pseudo-elements. Resource hints, loader cleanup IDs/function, WASI fetch/decoding, service-worker routing and generated output ownership are unchanged. Manual standalone desktop/narrow HTML previews reviewed; build/output refresh remains unrun.
- The source-owned HTML startup bar now has a scoped shining-blue fill for both determinate and indeterminate modes, and the footer displays an orange `v0.90.30` badge. The shine pseudo-element is explicitly disabled in performance/disabled-startup/reduced-motion modes. This static pre-WASM version string must be synchronized with `SkylineWeb.swift` when the application version changes; source reviewed, public outputs not regenerated, browser/build validation pending.
- Browser WASM module validation limits function signatures to 1000 parameters. Settings synchronization uses a client reference-backed snapshot to avoid oversized aggregate copy signatures; the old inspected development artifact contained 1001/1016-parameter settings-response helpers and must be rebuilt to incorporate the source fix.
- The app WASI loader performs one GET per WASM target. Webpack embeds the decoded
  WASM byte length from the build artifact so Brotli/Gzip response streams can
  report accurate decoded-byte progress without a second HEAD request.
- The source-owned `Sources/Service/skyline/media/workStartupOuterHUD.svg` is a transparent decorative background for Work startup only. It is included through the existing copied `skyline` resource path; its generated DevPublic/DistPublic copies require the next normal build/resource refresh (not performed with the source edit).
- `DevPublic` and `DistPublic` contain app/service JS, WASM, compressed WASM, HTML, manifest, favicon, and service worker outputs.
- `Sources/Service/skyline/js/speechRecognition.js` is the source-owned browser bridge exposed as `globalThis.PWASkylineSpeech`; it is copied through the existing `skyline` resource declaration and loaded only by the authenticated work shell.
- `Sources/Service/skyline/js/main.js` exposes `createSubCustomerLocationMap` for the subaccount manager's read-only location preview. It returns a local MapKit instance for caller-owned destruction and does not modify the legacy shared map/marker globals. Generated public copies require the normal resource/build refresh to include this helper.
- Asset-item history owns its `createAssetItemLocationMap` controller in `Sources/App/Snippits/CustAssetsView/CustAssets+AssetItemMapBridge.swift`. The mounted view installs this constant script when absent, so its factory ships with App/WASM instead of requiring a matching separately deployed main.js. The asset helper was removed from source main.js; legacy location helpers and MapKit SDK loading remain there/in the Work shell as before. Marker/history behavior is unchanged. A live failure on 2026-10-23 was traced to the deployed main.js lacking the new factory even on a fresh query-key request. Source/JavaScript syntax reviewed; a new App build is required, and corrected live rendering remains unverified.

## Rules

### PWA-001 — Service Target Ownership

Service-worker behavior, manifest metadata, icons, and copied resources are owned by the `Service` target and its source/resource files.

### PWA-002 — Public Outputs Are Outputs

`DevPublic/**` and `DistPublic/**` are generated/deployable output trees. Do not edit them for source-only changes unless the task explicitly requires output refresh or hotfixing deployed assets.

### PWA-003 — Path Integrity

Resource path changes must preserve manifest icon paths, service-worker registration path `./service.js`, app shell `main.html`, deep-link behavior, and static asset references.

## Implementation Guidance

- Validate both app and service-worker entry output when changing `WebSources/webpack.config.js`.
- Keep source resource updates under `Sources/Service/**` when possible.
- If editing public outputs, document whether the source files were also updated.
- Browser speech recognition requires a secure context in production (HTTPS; localhost is the normal development exception) and explicit user activation. It does not require a web-manifest microphone permission.
- PWASkyline does not currently define a restrictive microphone Permissions Policy or Content Security Policy in this repository. If deployment headers later restrict browser features, the hosting layer must allow same-origin microphone access, for example `Permissions-Policy: microphone=(self)`.
- The speech bridge must feature-detect browser support, detach recognizer handlers at session end, and never persist, upload, or automatically restart transcript capture.
