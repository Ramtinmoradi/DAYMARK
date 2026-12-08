# DAYMARK — Architecture Guide

## 1. Clean Architecture Layers

DAYMARK separates responsibilities into three strict layers:

1. **Domain Layer (`domain/`)**
   - Pure Dart only — zero imports from `flutter`, `hive`, `go_router`, or `data/`.
   - Contains `entities/`, `enums/`, `repositories/` (abstract interfaces), and `usecases/`.
   - Encapsulates all business rules, validation, sorting, filtering, progress calculations, and cross-entity policies (e.g., reassigning tasks to Unassigned when a project is deleted).

2. **Data Layer (`data/`)**
   - Implements Domain repository contracts (`repositories/*_impl.dart`).
   - Owns `models/` (JSON serialization and `toEntity()` / `fromEntity()` mapping) and `datasources/` (Hive storage access via `LocalStorage`).
   - Maps low-level exceptions (`StorageException`, `CorruptedDataException`, `NotFoundException`) into Domain `Failure`s via `ErrorMapper`.

3. **Presentation Layer (`presentation/`)**
   - Contains `bloc/` (state management), `pages/` (screens), and `widgets/` (feature UI components).
   - BLoCs depend exclusively on Domain UseCases injected via constructors.
   - Pages and widgets never import repositories, data sources, or Hive.

## 2. Dependency Direction

```
Presentation  ──▶  Domain  ◀──  Data
```

- `core/` provides shared cross-cutting primitives (`Failure`, `Result<T>`, `UseCase`, `LocalStorage`, `DateTimeUtils`, and `design_system/`).
- `shared/` provides cross-feature shell widgets (`DaymarkBottomNav`) and `BuildContext` extensions.

## 3. Feature Boundaries

- **`tasks`**: Owns `TaskEntity`, `SubtaskEntity`, `TaskRepository`, 14 task/subtask UseCases, `TaskListBloc`, `TaskDetailBloc`, `CreateTaskBloc`, and the `AllTasksPage`, `TaskDetailsPage`, and `CreateTaskPage` screens.
- **`projects`**: Owns `ProjectEntity`, `ProjectWithStats`, `ProjectRepository`, 5 project UseCases, `ProjectBloc`, and `ProjectsPage`. `DeleteProject` coordinates with `TaskRepository.moveProjectTasksToUnassigned` before deleting the project.
- **`dashboard`**: Owns `DashboardSummary`, `DashboardRepository` (notification read preference), `GetDashboardSummary`, `GetUpcomingDeadlines`, `MarkNotificationsRead`, `DashboardBloc`, and `TodayDashboardPage`.
- **`calendar`**: Owns `CalendarMonthData`, `GetTasksForCalendarMonth`, `GetTasksForCalendarDate`, `CalendarBloc`, and `CalendarPage`. Reads real tasks from `TaskRepository` without duplicating task storage.

## 4. Error Handling

- Data sources throw typed `AppException` subclasses (`StorageException`, `StorageInitializationException`, `CorruptedDataException`, `NotFoundException`).
- Repositories catch exceptions and return `ResultFailure(ErrorMapper.mapExceptionToFailure(e))`.
- UseCases validate inputs (returning `ValidationFailure`) and return `Result<T>`.
- BLoCs translate `ResultFailure` into explicit error states or non-destructive `operationError` messages displayed in the UI.
