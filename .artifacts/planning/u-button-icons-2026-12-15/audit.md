# Audit

- Source scope is UButtons.swift only; documentation adds the matching verified fact, memory pointer and archive entry.
- Both final button classes retain their existing constructors/theme classes and return Self from @discardableResult icon(Img).
- The shared helper removes old marked children through DOMElement.remove (framework lifecycle/parent bookkeeping), then appends the supplied image through appendChild.
- CSS order -1 shows the appended image first without displacing Web's first text node. The WASM branch creates an empty text node when necessary so later title updates retain the image.
- Caller-provided inline height is retained; unset height defaults to 1em. No label/state listener, event handler, colors, dependencies or generated outputs are introduced.
- Installed framework source and focused diff reviewed; scoped git diff --check passed for all four task files. The later repository-wide check reports whitespace only in the concurrent SearchCustomerView.swift edits, which were left untouched.
- Final hash audit detected a concurrent SearchCustomerView.swift change. This task never wrote that file; it remains untouched. All other tracked hash changes are within the four planned source/docs paths. Existing baseline user edits are preserved.
- No builds, compiler checks or tests were run; separate confirmation is required by AGENTS.md for this task. Browser behavior remains unverified.
- No staging or commit.
