# Calendar selection follow-up

## Scope

Source: SelectCalendarDate.swift only. Documentation: existing UI architecture fact and task archive entry. Architecture IDs SWWEB-001, SWWEB-003; no boundary changes.

## Findings

- Month navigation uses zero-based rollover (November -> month 0 in next year), but Foundation DateComponents uses one-based months. Unnormalized 0/13/14 values can be persisted in UI state and normalized differently when building dates.
- Grid dates are constructed with Calendar.current and labeled using Date.monthName in Monterrey; UTC month-start instants therefore display the preceding month.
- Today fields use mixed timezone-dependent extensions; grid callbacks read mutable month/year instead of the month/year whose cells were rendered.

## Reviewed implementation plan

Use the existing business calendar for today, month navigation, grid construction, weekday layout and timestamp construction. Advance/retreat whole month-start dates using Calendar.date(byAdding: .month), then extract normalized year/month. Preserve the existing no-back-before-current-month policy. Bind each grid to a captured displayed year/month and derive labels/weekdays from the same business calendar. Validate restored year/month/day to avoid silent normalization; fall back to today for malformed saved stamps. Preserve time validation, callback shape, workload/priority behavior, teardown and previous timezone fix.

Reviewed against current source and callers: all stamps use year/month/day; source change stays within the picker and does not change API or persisted models. User explicitly requested the follow-up date-selection fix. Earlier permission for focused Swift date-conversion checks continues for the expanded focused regression harness; no full build is authorized.

## Completion

Extract production calendar/date/navigation code into focused Swift regression checks for Dec 17 2026, November/December/January/February navigation, reverse navigation, lower-bound policy, leap-day grid lengths and labels, saved stamps, timezone midnight and callback stamp/instant consistency. Run under UTC, Los Angeles and Monterrey. Review task-relative diff, scoped whitespace and tracked-file hashes. Full browser/App remains unverified unless separately validated.
