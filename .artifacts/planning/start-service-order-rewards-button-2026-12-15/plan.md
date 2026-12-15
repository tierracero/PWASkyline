# StartServiceOrder rewards header button

Reviewed scope: replace the old rewards block at ~970 and its unused card display property. Insert the approved blue and gold USmallButton with `.float(.right)` at the header TODO. Reuse `.icon(Img)` with the supplied transparent Level Up asset as a copied Service source resource. Update the source map, UI verified fact and task archive. Relevant IDs SWWEB-001/002/003 and PWA-001/002/003. No deployment, public resources regeneration or changes to the order or rewards API.

Use the existing configured-program condition and bind the label to `cardId`: `Activar Recompensas` for an empty ID and the requested literal `0 Puntos` for an enrolled card. Disable activation for the enrolled state. Preserve the existing `activateRewards()` flow and account-type handling, `buildUI` card loading, and required/recommended rewards checks during order creation. Keep the benefits text available via the action tooltip and clear header floats before the order columns.

Audit using a task-relative diff against the existing user edits, active/inactive/unconfigured paths, API and packaging source review, alpha and asset path inspection, whitespace and Git status. Build and test commands require explicit confirmation under AGENTS.md and will not run for this change.
