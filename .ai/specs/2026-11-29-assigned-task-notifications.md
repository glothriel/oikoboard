# System notification when someone changes a task assigned to me

Source: issue #93.

## Goal
When another household member completes, reopens, deletes or edits a task assigned to me, my Android phone shows a system notification, so I notice it without opening the app.

## Requirements
- R1: Completing, reopening, deleting or editing a task by member A creates an alert for the task's assignee B (the assignee before the change), unless A is B.
- R2: A change by a non-human actor (recurring template, cleanup job, no member id) creates no alert; unassigned tasks create none.
- R3: A reorder (only `position` changes) is not an edit and creates no alert. Completed wins over edited when both happen in one write.
- R4: The app shows one Android system notification per new alert, with generic localized text (en/pl) naming the actor and the task title, and not what was edited.
- R5: Each alert is notified once: reconnects, snapshots and app restarts do not repeat old alerts.
- R6: Notifications work while the app process is alive and connected (foreground or background). Killed app, web, iOS: no notification.
- R7: There is no setting to silence them; the Android 13+ notification permission is requested once, when the signed-in app first starts.
- R8: The feature works in the mock backend (`OIKO_API=mock`): another member's simulated change to my task produces the notification call.

## UI
- No new screens. System notification only; the one-time Android permission prompt.

## Out of scope
- Real push (FCM, server sending); web and iOS; opening the task from a notification tap (it just opens the app).
- Notifications for newly assigned tasks (the inbox already covers it), comments, other modules; per-event settings.

## Decisions and why
- New table `todo_alerts` + view `todo.alerts{member_id}`, not new `todo_inbox` kinds: `InboxKind.values.byName` in released apps throws on unknown kinds, and alerts would clutter the inbox. A separate entity is additive and ignored by old apps.
- Server writes alerts in the same transaction as the item write (like `notifyItem`): only the server knows the actor; the change feed rows the client sees carry none. Actor exclusion and R2 are then plain server rules.
- Alert rows do not reference the task (no FK to `todo_items`): a delete cascades it away, so the alert keeps `item_id` as a plain column and stores the title. Cascade deletes of a whole list create no alerts.
- Alert snapshot is the last 20 alerts of the member from the last 7 days; no purge job (volume is tiny).
- Dedupe (R5): the app stores the `created_at` of the last notified alert per member on this device (`shared_preferences`, key like the other `oiko.*` keys); only newer alerts notify. First run on a device stores "now" and notifies nothing.
- Library: `flutter_local_notifications` (Android only; no other target configured). Hidden behind a small `Notifier` interface so tests inject a fake.
- Actor name comes from the existing family/members provider; if unknown, the text falls back to a neutral "Someone".

## Backward compatibility
Additive: a new table, entity type and view; no existing endpoint, entity or migration changes. Older apps never subscribe to `todo.alerts` and are unaffected; a newer app on an older server must tolerate the view being unknown (no notifications, no crash).
