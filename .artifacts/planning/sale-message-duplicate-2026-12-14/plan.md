# Duplicate sale-message POST

## Diagnosis
DetailView has one send call per callback. ConfirmMobilePhone invokes its callback for every click or Enter, never closes after submission, and has no submission guard. DetailView also permits multiple confirmation instances and concurrent sends. The user confirmed two POSTs; exact browser event sequence remains unobserved.

## Reviewed plan
Scope: SalePoint+DetailView.swift and shared ConfirmMobilePhone.swift (only two callers, both sale-message flows). IDs: SWWEB-001/002/003; API-001/002 contracts preserved. Review traced the click/key handlers, both confirmation consumers, the pinned Web click registration and XMLHttpRequest.send implementation; no transport retry or second explicit send was found.

1. Make each valid phone confirmation single-use and close it before callback dispatch. Empty input remains editable.
2. Own one DetailView confirmation; prevent concurrent sends, validate/snapshot the sale before opening, remove its popup on parent teardown, release the request guard and loading overlay on load/error. Register handlers before sending.
3. Preserve all user edits, request headers/URL/payload, existing response handling and payment behavior. No backend, generated files or dependency changes.
4. Update verified UI facts, durable memory and task archive. Audit the task-relative diff and tracked file hashes.

## Completion criteria
Repeated confirmation cannot invoke the callback twice; only one detail popup/request can be active; closing and failure allow a fresh attempt; existing edits are preserved. Source and diff review are the verification for this task unless the user separately confirms builds/tests per AGENTS.md. Live browser event reproduction remains unverified.
