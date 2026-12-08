# DAYMARK — Architectural & Design Decisions

## 1. Design Document Conflict Resolutions
- **FAB Dimensions**: `daymark_flutter_ready_component_documentation.md` (Section 1.5/4.1) specifies `48 × 48px` (`w-12 h-12`), while `today_dashboard.html` (line 223) renders `w-14 h-14` (`56 × 56px`). Per project instructions prioritizing the actual screen implementation for visual behavior, `AppFab` uses `56 × 56px`.
- **Task Status & Overdue Display**: The HTML data model stores `'Active'` and `'Completed'` statuses, while the UI displays `'In Progress'`, `'Done'`/`'Completed'`, and `'Overdue'` (derived when active and `dueDate < today`). Domain `TaskStatus` uses `{ active, completed }`, and `TaskEntity.isOverdue(referenceToday)` derives overdue state cleanly without duplicating status persistence.
- **Create New Task Initial Values**: `create_new_task.html` pre-populates demo values (`"Prepare Q1 hiring plan"`) for previewing. The Flutter `CreateTaskPage` starts with empty title/description fields and hint placeholders so users can immediately type or trigger validation on empty submit.

## 2. Persistence Strategy (JSON-in-Hive without Codegen)
- `HiveLocalStorageImpl` stores JSON-encoded records in Hive boxes (`daymark_tasks_box`, `daymark_projects_box`, `daymark_settings_box`) rather than generated `TypeAdapter`s. This keeps Hive adapters out of domain entities, simplifies schema evolution, and allows deterministic `CorruptedDataException` detection without silently overwriting corrupted user data.

## 3. Offline-Safe Typography
- `AppTypography` references `Mulish`, `Instrument Sans`, and `Source Code Pro` directly via `fontFamily` rather than runtime HTTP `google_fonts` fetching, ensuring deterministic rendering and offline test execution.

## 4. State Management Granularity
- Each feature owns dedicated BLoCs (`DashboardBloc`, `TaskListBloc`, `TaskDetailBloc`, `CreateTaskBloc`, `ProjectBloc`, `CalendarBloc`) scoped to its route via `BlocProvider`, avoiding global mutable state.
