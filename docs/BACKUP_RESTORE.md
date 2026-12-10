# DAYMARK V1 — Local JSON Backup & Restore Specification

DAYMARK V1 provides 100% offline **JSON Backup & Restore** from the Profile screen (`lib/features/backup/`), allowing users to copy or import their workspace without any network connection or cloud account.

---

## 1. JSON Schema (`schemaVersion: 1`)

```json
{
  "app": "DAYMARK",
  "schemaVersion": 1,
  "exportedAt": "2026-12-10T12:00:00.000Z",
  "tasks": [
    {
      "id": "t_...",
      "title": "...",
      "description": "...",
      "projectId": "p_... or null",
      "priority": "high | medium | low",
      "status": "active | completed",
      "dueDate": "YYYY-MM-DD",
      "dueTime": "HH:mm",
      "reminderEnabled": true,
      "reminderOffsetMinutes": 30,
      "createdAt": "YYYY-MM-DD",
      "updatedAt": "YYYY-MM-DD",
      "subtasks": [
        { "id": "s_...", "title": "...", "isDone": false }
      ]
    }
  ],
  "projects": [
    {
      "id": "p_...",
      "name": "...",
      "category": "work | personal | design | health | finance",
      "dueDate": "YYYY-MM-DD or null",
      "createdAt": "YYYY-MM-DD"
    }
  ],
  "settings": {
    "displayName": "...",
    "hasCompletedOnboarding": true,
    "languageCode": "en | fa",
    "acknowledgedUpcomingSignature": "..."
  }
}
```

### Excluded Internal Metadata
- `daymark_migration_box` (`migrationBox`) and `daymark_reminders_box` (`remindersBox`) are intentionally excluded from backups because storage migration flags and OS notification integer IDs are device-local.

---

## 2. Validation & Atomic Rollback Guarantees

Before mutating any Hive box, `BackupRepositoryImpl.validateBackupJson` verifies:
1. Non-empty, syntactically valid JSON object.
2. Supported `schemaVersion` (`1 <= schemaVersion <= AppConstants.backupSchemaVersion`).
3. `tasks` and `projects` are JSON arrays.
4. Every project and task record deserializes cleanly (`ProjectModel.fromJson` / `TaskModel.fromJson`) with no duplicate IDs.
5. `settings` (when present) is a valid JSON object.

During `importBackupJson`:
1. Existing `tasksBox`, `projectsBox`, and `settingsBox` contents are snapshotted in memory.
2. Boxes are cleared and replaced with validated backup records.
3. If any write fails, the pre-import snapshot is restored via best-effort rollback.
4. After import succeeds, `ReminderRepository.reconcileAllReminders` runs immediately so all restored active tasks have their local scheduled notifications re-registered in the restored language.
