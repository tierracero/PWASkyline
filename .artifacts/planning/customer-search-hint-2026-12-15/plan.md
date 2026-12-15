# Customer search placeholder hint

Reviewed scope: replace only the empty placeholder at SearchCustomerView.swift line 96 with the requested Spanish keyboard-navigation message and actual up/down arrow images. Reuse the existing arrow_up2.png asset, rotating its second instance 180 degrees. Preserve the centered full-size table treatment and user-owned search/layout edits. IDs SWWEB-001/002; no theme/behavior/keyboard handler changes or generated assets.

Use table/cell markup locally because noResult(label:) accepts only plain text. Add descriptive alt text for both arrow images and inline wrapping/alignment. Update the task archive for completion. Verify source/asset path, scoped diff/whitespace and tracked hashes. No builds/tests without separate confirmation per AGENTS.md; this is presentation copy only and does not implement navigation.

## User refinement
The user supplied ⬆️ as the desired icon style. Use ⬆️ and ⬇️ directly in the existing noResult(label:) string, removing the intermediate image/table markup. Final scope is the placeholder label and adjacent blank whitespace only.
