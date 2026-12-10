# DAYMARK V1 — Local JSON Backup & Restore Specification

DAYMARK V1 provides 100% offline **JSON Backup & Restore** from the Profile screen (`lib/features/backup/`). Users can save a backup file or select a local JSON file to restore without any network connection or cloud account.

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
        { "id": "s_...", "title": "...", "done": false }
      ]
    }
  ],
  "projects": [
    {
      "id": "p_...",
      "name": "...",
      "category": "Product | Client | Internal",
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
2. Exact supported `schemaVersion` (`AppConstants.backupSchemaVersion`).
3. `tasks` and `projects` are JSON arrays.
4. Required application metadata and a valid export timestamp.
5. Every project and task record has required fields and valid types/enums/dates.
6. Task/project IDs are unique and every task project reference exists in the backup.
7. Settings contains required fields with valid types and supported language codes.

During `importBackupJson`:
1. Existing `tasksBox`, `projectsBox`, and schema-owned settings are snapshotted in memory.
2. Tasks and projects are replaced with validated backup records.
3. Only schema-owned settings are changed; unknown future settings remain untouched.
4. If any write or reconciliation step fails, the prior data and settings are restored.
5. Rollback failures are returned together with the original failure; they are never swallowed.
6. After import succeeds, `ReminderRepository.reconcileAllReminders` runs immediately so restored active tasks have local scheduled notifications re-registered in the restored language.

## 3. File Workflow

- Export generates `daymark_backup_YYYY-MM-DD.json` and opens the platform save dialog.
- Import opens the platform JSON picker, validates the selected file, and shows a replacement confirmation before restoring.
- Cancellation is non-destructive.
- File selection/save errors and validation errors are localized.
