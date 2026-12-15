# SelectCalendarDate callback timezone correction

## Scope and architecture

- Source: `Sources/App/Snippits/SelectCalendarDate.swift`, callback date construction only.
- Documentation: verified fact in `SWIFWEB_APP_ARCHITECTURE.md` and completion entry in `TASKS_ARCHIVE.md`.
- IDs: SWWEB-001 and SWWEB-003; no architecture boundary or API contract change.

## Diagnosis

The picker constructs the entered wall-clock time with Calendar.current, while callback consumers display it in America/Monterrey. A UTC runtime therefore returns an instant six hours earlier than intended. Existing user work already removed the callback's hardcoded six-hour addition.

## Implementation

Use the existing TCFundamentals DateRangeSelection.calendar for callback construction, preserving the direct Unix timestamp, signature, validation, priority and teardown. Keep all other picker behavior and existing user edits.

## Plan review

Reviewed against callback consumers and the installed dependency source: the public business calendar is Gregorian America/Monterrey with a fixed-zone fallback. It is already consumed by PWA range views. This is a focused calendar-selection correction; source mutation is authorized by the user's fix request. No additional planning approval is required by the workflow text.

## Completion criteria

- Review the task-relative source diff and confirm no manual timestamp offset is added.
- Confirm the selected wall time is interpreted by the business calendar before returning epoch seconds.
- Review whitespace and git status, compare tracked file hashes to preserve unrelated changes.
- Run focused Swift conversion checks only if separately confirmed by the user. Otherwise record source-only validation; App build and browser behavior remain unverified.
