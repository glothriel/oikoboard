# Tasks

## [ ] T1: Server: alerts for changes to a task assigned to someone else
**Goal:** The server records an alert for the assignee whenever another member completes, reopens, deletes or edits their task, and serves them in a realtime view.
**Acceptance criteria:**
- Complete, reopen, edit and delete of an assigned task by another member each give the assignee one alert of kind `completed`, `reopened`, `edited` or `deleted` (R1).
- No alert for own changes, unassigned tasks, non-member actors, or position-only edits; done+edit gives `completed` (R2, R3).
- A client subscribed to `todo.alerts{member_id}` gets the snapshot and live upserts of its own alerts only (R5).
**Changes:**
- `server/migrations/00023_todo_alerts.sql` — table `todo_alerts` (kind CHECK, item_id plain column, actor, title, timestamps, version), member index, `oiko_track`; follows 00014 without the item FK.
- `server/internal/modules/todo/alerts.go` — `Alert` model, `alertsView` (`todo.alerts{member_id}`, last 20 from 7 days), `notifyItemChange` and `notifyItemDeleted`.
- `server/internal/modules/todo/todo.go` — register the view; call notifiers from `updateItem` (detect position-only) and a new `deleteItem` that loads the item first.
- `server/internal/app/alerts_test.go` — HTTP-level tests next to `inbox_test.go`: each kind, own change, unassigned, position-only, snapshot/view scoping.
- `docs/backend-realtime.md` — add the `todo_alerts` table and `todo.alerts` view to the table/view lists.

## [ ] T2: App: system notification for new alerts (Android, mock and API)
**Goal:** The signed-in app turns each new alert into a localized Android system notification.
**Acceptance criteria:**
- A new alert for me produces exactly one notification call with actor name and task title, in the app locale; nothing for old alerts, restarts or reconnects (R4, R5).
- The notification permission is requested once at start on Android 13+; nothing happens on web (R6, R7).
- In the mock backend, a simulated change by another member to a task assigned to me yields the notification call; own changes do not (R8).
**Changes:**
- `app/pubspec.yaml`, `AndroidManifest.xml` — add `flutter_local_notifications` and `POST_NOTIFICATIONS`, plus what the plugin needs to build (e.g. desugaring in gradle).
- `app/lib/modules/todo/models.dart` — `TodoAlert` (id, kind enum, itemId, listId, actorId, title, createdAt) with `fromJson`; unknown kinds are skipped, not thrown.
- `app/lib/modules/todo/repository.dart` — `watchAlerts()`: Api via `sync.watch('todo.alerts')`; Mock writes the same rows in `updateItem`/`deleteItem` per the server rules.
- `app/lib/core/notifications.dart` — `Notifier` interface (`requestPermission`, `show(title, body)`), `LocalNotifier` over the plugin (no-op off Android), provider `notifierProvider`.
- `app/lib/modules/todo/alert_notifications.dart` — listener on `watchAlerts()`: last-notified `created_at` in prefs, text from l10n and family provider, calls `Notifier`; started from the signed-in shell.
- `app/lib/l10n/app_en.arb`, `app/lib/l10n/app_pl.arb` — channel name, and one string per kind (`completed`, `reopened`, `edited`, `deleted`) with actor and title placeholders; plus the "Someone" fallback.
- `app/test/alert_notifications_mock_test.dart` — fake `Notifier` + mock backend: each kind notifies once, own and old alerts don't, restart doesn't repeat, Polish text.
