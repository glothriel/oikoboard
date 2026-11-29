# Measurements history only for the selected member

Source: issue #94.

## Goal
The Measurements screen lists history rows only for the member selected in the chips (default: the current user), matching the trend chart above the list.

## Requirements
- R1: The history list shows only the selected member's measurements, newest first as today.
- R2: Selecting another chip switches the list to that member.
- R3: A selected member with no measurements still sees the chips, an empty chart and no rows; the full-screen empty state shows only when the household has no measurements at all.
- R4: Delete-with-undo and the add button (preselecting the selected member) keep working.

## UI
- Measurements screen: the history list is filtered by the selected member chip; no visual change otherwise.

## Out of scope
- Server/API changes, the weigh-in and profile screens, the chart.

## Decisions and why
- Reuse the existing `mine` list in `measurements_screen.dart` for the rows: it already filters by member and the chart uses it, so no new state or provider.
- Keep the per-row avatar: harmless and no extra change; all rows now belong to one member.
- Keep the household-wide empty check on `all`: lets users reach the chips and switch members when the selected one has none.
- No mockup needed: no new or restyled view, only a filtered list.

## Backward compatibility
None: app-side display filter only, no data, API, protocol or l10n change.
