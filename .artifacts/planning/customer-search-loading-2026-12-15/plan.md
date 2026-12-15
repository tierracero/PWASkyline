# Customer-search input loading class

Reviewed scope: SearchCustomerView.swift only, plus the task archive. IDs SWWEB-001/002/003; reuse existing .isLoading and UI checklist. Preserve existing user autosuggest/search/layout edits, callbacks, debounce, result rendering and validation. No API/theme/dependency changes.

The view has two searchAccount call sites (typing and manual search). The wrapper invokes its callback for HTTP success, decode/missing-data failure and XHR error. Add a private outstanding-request counter with begin/end helpers: attach .isLoading immediately before each request, decrement on callback entry before any early returns, remove only once the count reaches zero. Teardown resets the count/removes the class. Do not disable the input or alter searches.

Completion: inspect both start/completion paths, invalid/no-request paths, overlapping responses and teardown; review focused diff/whitespace and baseline hashes. No new tests for this reversible UI class change. Builds/tests require separate confirmation and will not run without it.
