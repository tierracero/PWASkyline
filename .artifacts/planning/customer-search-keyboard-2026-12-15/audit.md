# Keyboard navigation source audit

- Installed KeyboardEvent exposes code, isComposing and repeat; handled keys use keydown and preventDefault/stopPropagation. The old input keyup submission handler is removed. IME composing keys are untouched and repeated Enter is ignored.
- Optional highlighted UUID defaults to the first account for every results update, resets to nil for empty results, and is resolved against the current array before selecting. One-shot completion remains the existing parent-callback gate.
- Navigation guards mount/completion/empty state before index access. Present selection moves by one with 0...count-1 clamping; missing selection chooses the first (down) or last (up). Input focus uses preventScroll.
- Row/container bounds and scrollTop adjust the local panel only when the row extends above/below its visible rectangle; nonnegative upward clamping avoids underflow.
- Per-view unique IDs connect combobox, listbox and options; active-descendant and selected attributes track highlight. Newly rendered cards initialize selection attributes from current state.
- State-bound background/border APIs were checked against Web declarations and existing PWA usages. Existing user card markup and normal slate style are preserved. Selection colors use the existing shared accent and explicit RGB #252c3b.
- Accounts listeners clear old row references before reactive rendering. Teardown clears highlight/row references and owned listeners. No search/API/payload/validation/loading changes.
- Focused source/diff and task-relative whitespace reviewed. No builds, compiler checks, tests or live keyboard/browser validation ran; AGENTS.md requires separate confirmation for build/test commands. No staging or commit.

No unrelated tracked-file hashes changed during this task.
