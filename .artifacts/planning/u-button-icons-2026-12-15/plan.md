# U button icon helper

## Scope and reviewed plan
User requests a chainable .icon(Img) on ULargeButton and variants. The existing variants are ULargeButton and USmallButton in Controls/UButtons.swift. IDs SWWEB-001/002/003. Apply the shared UI checklist; no architecture boundary changes. Source scope is that file only, with UI verified facts, durable project memory and task archive updates. Preserve all existing user edits and do not change current consumers or themes.

The installed Web BaseActiveStringElement writes through innerText. In WASM it updates the first text node, or clears children if the first node is not text. Therefore keep the real image appended after the leading title text node and use flex order -1 to display it first. Seed an empty leading text node when needed so initially empty and future empty labels preserve the image. Use framework DOMElement removal for replacement and child registration for lifecycle; do not add listeners or alter constructors.

Expose @discardableResult public icon(_ image: Img) -> Self on both sizes, backed by one fileprivate helper. Replace marked prior icons; preserve supplied image attributes and explicit height, using 1em when no inline height exists. Add only icon-related layout/default sizing; leave colors and current theme classes intact.

## Completion criteria
Review methods on both variants, leading-image display, replacement, first-node preservation and native/wasm source branches against the installed framework. Review the task diff/whitespace and tracked file hashes for unrelated work. No new tests for this low-impact reversible helper. Builds/tests require separate user confirmation per AGENTS.md and will not run without it; browser/runtime behavior remains unverified.
