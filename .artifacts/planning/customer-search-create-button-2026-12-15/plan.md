# SearchCustomerView create-account header action

Reviewed scope: resolve only the line-96 TODO by adding a discreet USmallButton labeled Crear Cuenta in VTitle's existing actions area. IDs SWWEB-001/002/003. Source scope SearchCustomerView.swift, with matching UI verified fact and archive entry. Use existing small-button styling at 13px/80% opacity; no new theme/palette/icon asset.

All three callers already open account creation when the callback receives an empty account array. The new explicit action calls existing one-shot completeSearch with the trimmed current search term and [] to enter that flow directly. No duplicate API request or independent creation UI is needed. Existing result selection, pending request protection, lower no-result action and user-owned Table.swift changes remain intact.

Completion: review title-action layout, empty-results caller behavior, current-term forwarding and one-shot completion; audit source/diff/whitespace and tracked-file preservation. No builds/tests/compiler invocation without separate confirmation.
