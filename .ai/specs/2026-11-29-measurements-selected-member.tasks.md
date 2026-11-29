# Tasks

## [ ] T1: Filter the measurements history by selected member
**Goal:** The history list shows only the selected member's measurements.
**Acceptance criteria:**
- Rows list only measurements of the selected chip's member; switching chips changes the rows (R1, R2).
- A member without measurements shows chips, an empty chart and no rows while others have data (R3).
- Delete with Undo and the add button still work for the selected member (R4).
**Changes:**
- `app/lib/modules/fitness/measurements_screen.dart` — build the rows from `mine` instead of `all`; keep the empty-state check on `all`.
- `app/test/fitness_screen_mock_test.dart` — add a test with two members' mock measurements: rows follow the chip, and a member with none shows no rows.
