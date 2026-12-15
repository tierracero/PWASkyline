# Barcode sizing audit

Cause verified in bundled JsBarcode renderer: setSvgAttributes replaces style with a transform declaration after setting width/height/viewBox. Inline sizing from PDVPrintEngine can therefore be lost.

Change: only renderSalePrint iframe-head CSS constrains sale and BC_ purchase SVGs, preserving intrinsic width for short codes and scaling long codes proportionally. No clipping or payload/module/quiet-zone changes. Existing PDVPrintEngine user edits untouched.

Validation: node --check passed; mocked iframe output check passed for both main/purchase selectors, stylesheet placement, height auto, retained purchase barcode generation and absence of overflow clipping. Initial mock had incorrect contentWindow shape; corrected mock passed without source changes. Focused git diff --check passed. No browser/physical-printer check or full build performed. Generated DevPublic/DistPublic copies unchanged; normal resource packaging is needed to use the fix. No commit.
