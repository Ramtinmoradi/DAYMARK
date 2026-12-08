# DAYMARK — Flutter Task Management Application

DAYMARK is a modern, offline-first mobile task management application built with Flutter, **Clean Architecture**, **Feature-based modularization**, **BLoC (`flutter_bloc`)**, **UseCase & Repository patterns**, **GetIt** dependency injection, **GoRouter** navigation, and **Hive** local persistence.

## Features

- **Today Dashboard**: Daily productivity hero summary (completed vs. total count, percentage, orange progress bar, remaining count, next active time), completed-day celebration banner, today's tasks with inline completion toggles, 7-day upcoming deadlines, notifications popover, and quick-create FAB.
- **All Tasks**: Live keyword search (title, description, project, date, priority, status), status filter chips (`All`, `Upcoming`, `Completed`), sort toggle (`Due Date` / `Priority`), grouped sections (`Overdue`, `Today`, `Tomorrow`, weekday groups, or priority groups), and empty-state recovery.
- **Task Details**: Full task summary, project pill, status/priority badges, due date & reminder metadata grid, subtask checklist with live progress bar and inline add/toggle/delete, `Mark Task Complete` / `Restore Completed Task` action, edit modal sheet, duplicate task, delete confirmation, and `Task Not Found` handling for invalid IDs.
- **Create New Task**: Validated form (required title, optional description, dynamic project pills + `Unassigned`, date & time pickers, priority selector, reminder switch & offset selector), unsaved-changes confirmation dialog, and persistence confirmation banner.
- **Projects**: Workspace KPI row (`Total Tasks`, `Completed`, `Progress`), category filter chips (`All`, `Product`, `Client`, `Internal`), project progress cards, project details drawer with task links, create/edit modal sheet, and safe project deletion (moves assigned tasks to `Unassigned` via `projectId = null`).
- **Calendar**: Monthly calendar grid with task indicator dots (accent orange for active high-priority tasks), `Today` shortcut, previous/next month navigation with selected-date clamping, and scheduled tasks list for the selected date.

## Architecture Overview

The codebase enforces strict **Clean Architecture** with three layers per feature (`Presentation`, `Domain`, `Data`) and inward-only dependencies:

- `Presentation → Domain`
- `Data → Domain`
- `Domain` has zero dependencies on Flutter, Hive, GoRouter, or Data.

```
lib/
├── main.dart
├── bootstrap.dart
├── app/
│   ├── app.dart
│   ├── router/
│   │   ├── app_router.dart
│   │   └── route_names.dart
│   └── di/
│       ├── injection.dart
│       ├── injection.config.dart
│       └── register_dependencies.dart
├── core/
│   ├── constants/
│   ├── design_system/
│   │   ├── theme/
│   │   ├── tokens/
│   │   └── widgets/
│   ├── error/
│   ├── network/
│   ├── result/
│   ├── storage/
│   ├── usecase/
│   └── utils/
├── features/
│   ├── calendar/
│   ├── dashboard/
│   ├── projects/
│   └── tasks/
└── shared/
    ├── extensions/
    └── widgets/
```

## State Management & UseCase Approach

- All business operations are encapsulated in single-responsibility `UseCase<Type, Params>` classes returning `Future<Result<Type>>`.
- Feature BLoCs (`DashboardBloc`, `TaskListBloc`, `TaskDetailBloc`, `CreateTaskBloc`, `ProjectBloc`, `CalendarBloc`) receive UseCases via constructor injection and never access repositories or data sources directly.
- Expected failures are represented by sealed `Failure` subclasses (`StorageUnavailableFailure`, `InvalidStoredDataFailure`, `TaskNotFoundFailure`, `ProjectNotFoundFailure`, `ValidationFailure`, etc.).

## Data Flow

`UI Event → BLoC → UseCase → Repository Contract (Domain) → Repository Implementation (Data) → LocalDataSource → LocalStorage (Hive)`

## Dependency Injection & Navigation

- **GetIt** (`lib/app/di/injection.config.dart`) registers `LocalStorage`, data sources, repositories, UseCases, and BLoC factories.
- **GoRouter** (`lib/app/router/app_router.dart`) manages a `StatefulShellRoute.indexedStack` for the 4 primary tabs (`Today`, `Tasks`, `Projects`, `Calendar`) and top-level routes (`/tasks/create`, `/tasks/:id`) that hide the bottom navigation bar.

## Local Persistence

- **Hive** (`HiveLocalStorageImpl`) persists tasks, projects, and settings in JSON-encoded records across `daymark_tasks_box`, `daymark_projects_box`, and `daymark_settings_box`.
- Sample data is seeded **only on first launch** when the box is empty and the seeded flag is unset.
- Corrupted data is detected and surfaced via `InvalidStoredDataFailure` without silently overwriting stored data.

## Setup, Run, Test & Build Instructions

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```
2. **Optional offline fonts**: Place `Mulish`, `Instrument Sans`, and `Source Code Pro` `.ttf` files in `assets/fonts/` and uncomment the `fonts:` section in `pubspec.yaml`.
3. **Run the app**:
   ```bash
   flutter run
   ```
4. **Analyze & Format**:
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   ```
5. **Run automated tests**:
   ```bash
   flutter test
   ```
6. **Build release**:
   ```bash
   flutter build apk --release
   # or
   flutter build ios --release
   ```
