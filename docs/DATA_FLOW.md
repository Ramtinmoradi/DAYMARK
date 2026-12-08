# DAYMARK — Data Flow

## End-to-End Request & Response Flow

```
UI Event
  │
  ▼
BLoC (Presentation)
  │  calls UseCase(Params)
  ▼
UseCase (Domain)
  │  validates input, applies business rules, calls Repository contract
  ▼
Repository Contract (Domain)
  │  implemented by
  ▼
Repository Implementation (Data)
  │  calls LocalDataSource, catches exceptions, maps via ErrorMapper
  ▼
Local Data Source (Data)
  │  serializes/deserializes Models, calls LocalStorage
  ▼
HiveLocalStorageImpl (Core)
  │  reads/writes JSON strings in Hive boxes
  ▼
Hive Boxes (daymark_tasks_box, daymark_projects_box, daymark_settings_box)
```

## Response Flow Back to UI

1. `HiveLocalStorageImpl` returns raw `Map<String, dynamic>` records (or throws `StorageException` / `CorruptedDataException`).
2. `LocalDataSource` converts JSON maps into `TaskModel` / `ProjectModel`.
3. `RepositoryImpl` converts models to immutable Domain entities (`TaskEntity`, `ProjectEntity`) wrapped in `Success(data)`, or maps exceptions to `ResultFailure(Failure)`.
4. `UseCase` applies any domain transformations (e.g., sorting, grouping, computing progress, reassigning tasks on project deletion) and returns `Result<T>`.
5. `BLoC` folds `Result<T>` into immutable `State` (`Loading`, `Loaded`, `NotFound`, `Error`, or `operationError`).
6. `BlocBuilder` / `BlocConsumer` renders the updated UI or triggers navigation / status toasts.
