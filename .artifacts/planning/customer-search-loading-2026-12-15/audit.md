# Audit

Both searchAccount sites have a matching begin/end loading helper. Start is after existing validation/debounce checks and immediately before the request; completion decrements before early returns, result assignment or caller callbacks. Wrapper load/decode/no-body/error cases all invoke callback. Overlapping completions remove the class only at zero outstanding requests; end clamps at zero for late callbacks after teardown. Teardown clears counter/class. No state binding, new listener, disabled field, request payload, validation, debounce or result behavior changes.

Task-relative diff reviewed; no trailing whitespace introduced. Existing user source edits preserved. No new tests for this reversible UI presentation change. No builds/tests/compiler or live browser validation ran. No staging/commit.

No unrelated tracked-file hashes changed during this task.
