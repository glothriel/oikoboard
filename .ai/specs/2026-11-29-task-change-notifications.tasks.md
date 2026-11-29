# Tasks

## [ ] T1: Server writes change entries for the assignee
**Goal:** Completing, reopening, deleting or editing a task by someone else notifies its assignee through the inbox.
**Acceptance criteria:**
- Entries for complete, reopen, delete, edit reach the assignee only, never the actor, with `kind` `reply` and `change` set (R1-R5).
- A deleted task's entry survives with null `item_id`; position-only and keep_forever-only patches write nothing (R2, R3).
- Existing inbox behaviour (assigned, mention, reply) is unchanged.
**Changes:**
- `server/migrations/00023_todo_inbox_change.sql` — add nullable `change text` to `todo_inbox` with a CHECK in (completed, reopened, deleted, edited); down drops it.
- `server/internal/modules/todo/inbox.go` — `InboxEntry.Change *string` (`json:"change"`), four change constants; `notices` keeps a change per member, ranked per R5; `save` fills `kind`/`change`.
- `server/internal/modules/todo/inbox.go` — `notifyItem` adds the before-assignee with the change derived from before/after (done flip, else edit of the listed fields); new `notifyItemDeleted(tx, actor, item)`.
- `server/internal/modules/todo/todo.go` — `deleteItem` becomes its own handler: load the item, call `notifyItemDeleted`, then delete, in one `core.Write` (list deletion keeps the generic path).
- `server/internal/app/inbox_test.go` — cases for each change, own change, unassigned, reassign, position-only, delete survival, rank when title and done change together.
- `docs/architecture.md` — one clause in the "Mentions and the inbox" paragraph: changes to tasks assigned to you.

## [ ] T2: App shows the change entries (real and mock)
**Goal:** The inbox words the new entries and the mock backend produces them like the server.
**Acceptance criteria:**
- The inbox sheet shows "<name> completed / reopened / deleted / changed “<title>”" in en and pl (R6).
- Tapping a deleted-task entry opens its list; unknown `change` values fall back to the reply wording instead of failing (R7).
- Mock `updateItem`/`deleteItem` write the same entries for the previous assignee when the actor differs, never for the actor.
**Changes:**
- Mockup: `centurion-mockups/issue-93` — reuse `InboxChange`/`InboxEntry.change` in `models.dart`, the tile switch in `inbox.dart`, the four l10n keys in both ARBs; its seed rows in `todo_module.dart` are demo data only.
- `app/lib/modules/todo/models.dart` — `enum InboxChange { completed, reopened, deleted, edited }`; `InboxEntry.change` parsed leniently from `change` (unknown or null = null).
- `app/lib/modules/todo/inbox.dart` — `_InboxTile` text switches on `entry.change` first, then `recurring`/`kind`.
- `app/lib/l10n/app_en.arb`, `app_pl.arb` — keys `todoInboxCompleted`, `todoInboxReopened`, `todoInboxDeleted`, `todoInboxEdited`, with `name` and `title` placeholders; regenerate l10n.
- `app/lib/modules/todo/repository.dart` — mock repository: `_Notices` carries the change with the same ranking; `updateItem` and `deleteItem` add the before-assignee (delete writes the entry with null `item_id` after `_deleteInbox`).
- `app/test/mentions_inbox_mock_test.dart` — mock cases: another member completes/edits/deletes my task shows the entry; my own change shows none; wording renders (extend the existing file).
