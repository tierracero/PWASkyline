# Customer search result cards

## Reviewed scope
User requests rendering the empty account row at line 105. Use the shared UI checklist and SWWEB-001/002/003. Source scope: SearchCustomerView.swift only; update verified UI facts and task archive. Preserve all current user layout, typing validation, manual-search callback contract and .isLoading tracking. No API/theme/dependency/generated changes.

## Findings and implementation
The list incorrectly hides when accounts is nonempty. Render existing VBox(.interactive) cards with business/personal name, folio, phone and email; permit click and focused Enter/Space selection. Existing consumers accept an array and already handle a singleton, so card selection passes [account]. Keep manual Buscar/Enter behavior and its full-array callback. Guard callback completion once so a clicked result plus an already-running manual request cannot trigger the parent twice. Teardown invalidates completion and removes account state listeners.

The current debounce and response checks compare captured values, allowing old queries to publish new rows. Compare against current self.term.purgeSpaces instead, clear accounts when the term changes, and require mounted/uncompleted state in delayed auto requests and their responses. Reuse existing request start/end loading helpers; always end loading before discarding a response. Preserve existing validation thresholds and 0.3-second delay.

## Completion criteria
Review shared CustAcctSearch fields, three caller callback contracts, reactive list/visibility, row content/click/key actions, one-shot completion, stale search responses, teardown and loading-counter pairing. Source/diff/whitespace/preservation audit only: no builds/tests/compiler invocation without explicit confirmation. Live browser/keyboard behavior remains unverified.
