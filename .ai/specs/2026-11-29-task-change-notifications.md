# Notify the assignee when someone changes their task

Source: issue #93.

## Goal
A member gets an in-app notification (an inbox entry) when another household member completes, reopens, deletes or edits a task assigned to them. No system notifications.

## Requirements
- R1: Completing a task assigned to member A by someone else adds an inbox entry for A; reopening a done task does the same.
- R2: Deleting a task assigned to A by someone else adds an entry for A that survives the deletion and opens the task's list.
- R3: Editing a task assigned to A by someone else (title, description, due date or time, assignee, list) adds an entry for A. The entry does not say what changed. Reordering and "keep forever" do not notify.
- R4: Nobody is notified about their own changes, and a task without an assignee notifies nobody.
- R5: When one change fits several kinds for the same member, one entry is written: new assignment, then completed/reopened, then mention, then edited.
- R6: The inbox shows the entries as "<name> completed / reopened / deleted / changed “<title>”" in English and Polish.
- R7: The same works on the mock backend. An older app that does not know the new entries still loads its inbox.

## UI
- Todo inbox sheet (app bar inbox): four new entry wordings; layout unchanged.
- Mockup: prototype on branch `centurion-mockups/issue-93`.

## Backward compatibility
Older apps parse `kind` strictly (`InboxKind.values.byName`) and would fail on a new kind value, so new entries keep `kind` = `reply` and carry a new nullable `change` column (migration, additive, existing rows stay null). Old apps show these entries as a generic reply; new apps word them by `change`. Same pattern as `recurring` (migration 18).

## Out of scope
- System, push or web notifications, FCM; a setting to turn the notifications off.
- Unassigned tasks, deleting a whole list, other modules.
- Saying what was edited; merging repeated edits into one entry.

## Decisions and why
- Reuse the inbox (`todo_inbox`) as the in-app surface: it already has live delivery, unread badge and tap-to-open; author asked for in-app only.
- Notify the assignee as it was before the change, so a person whose task is taken away is told too; the new assignee still gets "assigned".
- Edit = a changed title, description, due, due time, assignee or list. Position and keep_forever are excluded: dragging to reorder would spam.
- Deleted entries are written before the delete with `item_id` null (the FK would cascade-delete them otherwise); the list FK stays so the tap opens the list.
- No merging of repeated edits: the editor saves once per save, so keep it simple.
- Changes made by the server itself (recurring jobs, completed-task cleanup) have no human actor and are not covered, as they bypass the handlers.
