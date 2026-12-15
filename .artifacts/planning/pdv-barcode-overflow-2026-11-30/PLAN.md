# PDV barcode sizing

Reviewed scope: fix barcode overflow in PDVPrintEngine's renderSalePrint iframe. SWWEB-001, PWA-001/PWA-002 apply; no architecture boundary changes. Preserve pre-existing PDVPrintEngine edits.

Evidence: the bundled JsBarcode renderer sets SVG intrinsic width/height/viewBox and replaces style with transform:translate(0,0), erasing inline max-width/height settings. The print iframe has no receipt-specific stylesheet. Purchase-order BC_ SVGs have the same risk.

Implementation: add a stylesheet to renderSalePrint's iframe head targeting the main barcode and BC_ SVGs, max-width 100%, height auto, block centered. Keep intrinsic width for short codes, preserve the generated viewBox and full quiet zones for long codes. Do not crop or change payload/module configuration. No generated public edits.

Validation: JavaScript syntax check, focused renderer output inspection with a mocked iframe, source/diff review. No broad Swift build needed for a JavaScript/CSS-only fix. Browser/physical-printer verification remains separate.
