# DAYMARK — Flutter Task Management Application

DAYMARK is a modern, **100% offline-first, local-only** mobile task management application built with Flutter, **Clean Architecture**, **Feature-based modularization**, **BLoC (`flutter_bloc`)**, **UseCase & Repository patterns**, **GetIt** dependency injection, **GoRouter** navigation, and **Hive** local persistence.

## Offline-Only & Local Persistence

- **Single Source of Truth**: Hive is the sole persistence layer (`daymark_tasks_box`, `daymark_projects_box`, `daymark_settings_box`).
- **Zero Sample/Seed Data**: Fresh installations start completely empty (0 tasks, 0 projects, 0 subtasks, 0 unread notifications). Empty boxes remain empty.
- **One-Time Demo-Data Reset Migration**: On the first launch of this version, `HiveLocalStorageImpl` runs a versioned migration (`local_storage_version = 1`) stored in a dedicated `daymark_migration_box`. It clears pre-release demo data from `daymark_tasks_box`, `daymark_projects_box`, and `daymark_settings_box` once, and writes the version marker only after all clears succeed so interrupted migrations retry safely. Subsequent launches preserve all user-created data.
- **No Backend / No Networking**: The application makes zero HTTP requests, uses no remote APIs, and requires no internet connection. Backend integration and cloud synchronization are intentionally deferred to a future dedicated phase.

## Features

- **Today Dashboard**: Live daily productivity summary computed from Hive tasks (0-state ready), today's tasks with inline completion toggles, 7-day upcoming deadlines, notifications popover, and quick-create FAB.
- **All Tasks**: Live keyword search, status filter chips (`All`, `Upcoming`, `Completed`), sort toggle (`Due Date` / `Priority`), grouped sections, and empty-state `Create Task` / `Clear filters` recovery.
- **Task Details**: Task summary, metadata grid, subtask checklist with live progress bar and inline add/toggle/delete, complete/restore toggle, edit modal, duplicate task, delete confirmation, and `Task Not Found` handling.
- **Create New Task**: Validated form, dynamic project pills (`Unassigned` default when no projects exist), date/time pickers, priority selector, reminder preferences, and unsaved-changes confirmation.
- **Projects**: Workspace KPI row, category filter chips, project progress cards, project details drawer, create/edit modal, and safe project deletion (moves assigned tasks to `Unassigned`).
- **Calendar**: Monthly calendar grid with task indicator dots from real Hive tasks, `Today` shortcut, month navigation with selected-date clamping, and per-day task list.

## Setup, Run, Test & Build Instructions

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --release
```
