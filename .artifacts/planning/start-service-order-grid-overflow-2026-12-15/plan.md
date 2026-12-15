# Reviewed plan
Scope SWWEB-001, SWWEB-002. Change only StartServiceOrder scoped body/column sizing in TCCrystalSurfaceTheme.
Use flex allocation for body height, explicit scrolling, zero minimum width and height, content-sized grid rows and top-aligned columns. Preserve the current customer/equipment/charges arrangement and all callbacks.
The pasted inline height override exists in DevTools only and should disappear on reload.
Audit source diff and scoped whitespace checks. No build or tests planned for this CSS-only adjustment. Browser rendering remains to be checked.
Review passed. No shared component defaults or generated assets need editing.
