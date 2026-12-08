import 'package:daymark/core/error/exceptions.dart';
import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/projects/data/datasources/project_local_datasource_impl.dart';
import 'package:daymark/features/projects/data/models/project_model.dart';
import 'package:daymark/features/tasks/data/datasources/task_local_datasource_impl.dart';
import 'package:daymark/features/tasks/data/models/task_model.dart';
import 'package:daymark/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';

class InMemoryLocalStorage implements LocalStorage {
  final Map<String, Map<String, Map<String, dynamic>>> records = {};
  final Map<String, Map<String, bool>> bools = {};
  bool throwOnRead = false;
  bool throwCorrupted = false;

  @override
  bool get hasCorruptedData => throwCorrupted;

  @override
  bool get isInitialized => true;

  @override
  Future<void> init() async {}

  @override
  Future<void> deleteRecord(String boxName, String key) async {
    records[boxName]?.remove(key);
  }

  @override
  Future<List<Map<String, dynamic>>> readAllRecords(String boxName) async {
    if (throwOnRead) throw const StorageException('Storage unavailable');
    if (throwCorrupted) throw const CorruptedDataException('Corrupted JSON');
    return (records[boxName] ?? {}).values.toList();
  }

  @override
  Future<bool?> readBool(String boxName, String key) async {
    if (throwOnRead) throw const StorageException('Storage unavailable');
    return bools[boxName]?[key];
  }

  @override
  Future<Map<String, dynamic>?> readRecord(String boxName, String key) async {
    if (throwOnRead) throw const StorageException('Storage unavailable');
    if (throwCorrupted) throw const CorruptedDataException('Corrupted JSON');
    return records[boxName]?[key];
  }

  @override
  Future<void> writeAllRecords(
    String boxName,
    Map<String, Map<String, dynamic>> entries,
  ) async {
    records.putIfAbsent(boxName, () => {}).addAll(entries);
  }

  @override
  Future<void> writeBool(String boxName, String key, bool value) async {
    bools.putIfAbsent(boxName, () => {})[key] = value;
  }

  @override
  Future<void> writeRecord(
    String boxName,
    String key,
    Map<String, dynamic> value,
  ) async {
    records.putIfAbsent(boxName, () => {})[key] = value;
  }

  @override
  Future<String?> readString(String boxName, String key) {
    // TODO: implement readString
    throw UnimplementedError();
  }

  @override
  Future<void> writeString(String boxName, String key, String value) {
    // TODO: implement writeString
    throw UnimplementedError();
  }
}

class MockHiveInterface extends Mock implements HiveInterface {}

class MockBox extends Mock implements Box<dynamic> {}

void main() {
  test('TaskModel serializes and deserializes with TaskEntity accurately', () {
    final json = {
      'id': 't1',
      'title': 'Finalize Q4 Roadmap Deck',
      'description': 'Board appendix',
      'projectId': 'p1',
      'priority': 'High',
      'status': 'Active',
      'dueDate': '2026-12-05',
      'dueTime': '4:00 PM',
      'reminderEnabled': true,
      'reminderOffsetMinutes': 30,
      'createdAt': '2026-12-01',
      'updatedAt': '2026-12-05',
      'subtasks': [
        {'id': 's1', 'title': 'Draft summary', 'done': true},
      ],
    };

    final model = TaskModel.fromJson(json);
    final entity = model.toEntity();

    expect(entity.priority, TaskPriority.high);
    expect(entity.status, TaskStatus.active);
    expect(entity.dueDate, DateTime(2026, 12, 5));
    expect(entity.subtasks.single.isDone, isTrue);

    final roundTrip = TaskModel.fromEntity(entity).toJson();
    expect(roundTrip['title'], 'Finalize Q4 Roadmap Deck');
    expect(roundTrip['dueDate'], '2026-12-05');
  });

  test(
    'Empty storage remains empty with zero automatic sample-data seeding',
    () async {
      final storage = InMemoryLocalStorage();
      final taskDs = TaskLocalDataSourceImpl(storage);
      final projectDs = ProjectLocalDataSourceImpl(storage);

      final tasks = await taskDs.getAllTasks();
      final projects = await projectDs.getAllProjects();

      expect(tasks, isEmpty);
      expect(projects, isEmpty);
    },
  );

  test(
    'User-created tasks and projects persist across data source restarts',
    () async {
      final storage = InMemoryLocalStorage();
      final taskDs1 = TaskLocalDataSourceImpl(storage);
      final projectDs1 = ProjectLocalDataSourceImpl(storage);

      await projectDs1.createProject(
        const ProjectModel(
          id: 'p_user_1',
          name: 'My Project',
          category: 'Product',
          dueDate: '2026-12-20',
          createdAt: '2026-12-08',
        ),
      );
      await taskDs1.createTask(
        const TaskModel(
          id: 't_user_1',
          title: 'User Task',
          description: 'Persisted locally',
          projectId: 'p_user_1',
          priority: 'High',
          status: 'Active',
          dueDate: '2026-12-09',
          dueTime: '10:30 AM',
          reminderEnabled: true,
          reminderOffsetMinutes: 30,
          createdAt: '2026-12-08',
          updatedAt: '2026-12-08',
          subtasks: [],
        ),
      );

      // Simulate app restart with new data source instances on same storage
      final taskDs2 = TaskLocalDataSourceImpl(storage);
      final projectDs2 = ProjectLocalDataSourceImpl(storage);

      final loadedProjects = await projectDs2.getAllProjects();
      final loadedTasks = await taskDs2.getAllTasks();

      expect(loadedProjects.length, 1);
      expect(loadedProjects.single.name, 'My Project');
      expect(loadedTasks.length, 1);
      expect(loadedTasks.single.title, 'User Task');
    },
  );

  test('TaskRepositoryImpl maps StorageException and CorruptedDataException to Failures', () async {
    final storage = InMemoryLocalStorage()..throwOnRead = true;
    final repo = TaskRepositoryImpl(TaskLocalDataSourceImpl(storage));

    final unavailable = await repo.getAllTasks();
    expect(unavailable.isFailure, isTrue);
    expect(unavailable.failureOrNull, isA<StorageUnavailableFailure>());

    storage.throwOnRead = false;
    storage.throwCorrupted = true;
    final corrupted = await repo.getAllTasks();
    expect(corrupted.isFailure, isTrue);
    expect(corrupted.failureOrNull, isA<InvalidStoredDataFailure>());
  });

  group('HiveLocalStorageImpl versioned one-time reset migration', () {
    late MockHiveInterface mockHive;
    late MockBox tasksBox;
    late MockBox projectsBox;
    late MockBox settingsBox;
    late MockBox migrationBox;

    setUp(() {
      mockHive = MockHiveInterface();
      tasksBox = MockBox();
      projectsBox = MockBox();
      settingsBox = MockBox();
      migrationBox = MockBox();

      when(() => tasksBox.isOpen).thenReturn(true);
      when(() => projectsBox.isOpen).thenReturn(true);
      when(() => settingsBox.isOpen).thenReturn(true);
      when(() => migrationBox.isOpen).thenReturn(true);

      when(() => mockHive.openBox<dynamic>(StorageKeys.tasksBox))
          .thenAnswer((_) async => tasksBox);
      when(() => mockHive.openBox<dynamic>(StorageKeys.projectsBox))
          .thenAnswer((_) async => projectsBox);
      when(() => mockHive.openBox<dynamic>(StorageKeys.settingsBox))
          .thenAnswer((_) async => settingsBox);
      when(() => mockHive.openBox<dynamic>(StorageKeys.migrationBox))
          .thenAnswer((_) async => migrationBox);
    });

    test(
      'clears all three data boxes once when migration marker is absent',
      () async {
        when(() => migrationBox.get(StorageKeys.storageVersionKey))
            .thenReturn(null);
        when(() => tasksBox.clear()).thenAnswer((_) async => 0);
        when(() => projectsBox.clear()).thenAnswer((_) async => 0);
        when(() => settingsBox.clear()).thenAnswer((_) async => 0);
        when(
          () => migrationBox.put(
            StorageKeys.storageVersionKey,
            StorageKeys.currentStorageVersion,
          ),
        ).thenAnswer((_) async {});

        final storage = HiveLocalStorageImpl(
          hive: mockHive,
          skipFlutterInit: true,
        );
        await storage.init();

        verify(() => tasksBox.clear()).called(1);
        verify(() => projectsBox.clear()).called(1);
        verify(() => settingsBox.clear()).called(1);
        verify(
          () => migrationBox.put(
            StorageKeys.storageVersionKey,
            StorageKeys.currentStorageVersion,
          ),
        ).called(1);
      },
    );

    test(
      'does NOT clear boxes on subsequent launches after migration completes',
      () async {
        when(() => migrationBox.get(StorageKeys.storageVersionKey))
            .thenReturn(StorageKeys.currentStorageVersion);

        final storage = HiveLocalStorageImpl(
          hive: mockHive,
          skipFlutterInit: true,
        );
        await storage.init();

        verifyNever(() => tasksBox.clear());
        verifyNever(() => projectsBox.clear());
        verifyNever(() => settingsBox.clear());
      },
    );

    test(
      'retries safely if interrupted during reset without writing marker',
      () async {
        when(() => migrationBox.get(StorageKeys.storageVersionKey))
            .thenReturn(null);
        when(() => tasksBox.clear()).thenAnswer((_) async => 0);
        when(() => projectsBox.clear()).thenThrow(Exception('Disk I/O error'));

        final storageAttempt1 = HiveLocalStorageImpl(
          hive: mockHive,
          skipFlutterInit: true,
        );

        await expectLater(
          storageAttempt1.init(),
          throwsA(isA<StorageInitializationException>()),
        );
        verifyNever(
          () => migrationBox.put(
            StorageKeys.storageVersionKey,
            StorageKeys.currentStorageVersion,
          ),
        );

        // Retry succeeds when storage recovers
        when(() => projectsBox.clear()).thenAnswer((_) async => 0);
        when(() => settingsBox.clear()).thenAnswer((_) async => 0);
        when(
          () => migrationBox.put(
            StorageKeys.storageVersionKey,
            StorageKeys.currentStorageVersion,
          ),
        ).thenAnswer((_) async {});

        final storageAttempt2 = HiveLocalStorageImpl(
          hive: mockHive,
          skipFlutterInit: true,
        );
        await storageAttempt2.init();

        verify(
          () => migrationBox.put(
            StorageKeys.storageVersionKey,
            StorageKeys.currentStorageVersion,
          ),
        ).called(1);
      },
    );

    test(
      'retries safely if interrupted while writing migration marker',
      () async {
        when(() => migrationBox.get(StorageKeys.storageVersionKey))
            .thenReturn(null);
        when(() => tasksBox.clear()).thenAnswer((_) async => 0);
        when(() => projectsBox.clear()).thenAnswer((_) async => 0);
        when(() => settingsBox.clear()).thenAnswer((_) async => 0);
        when(
          () => migrationBox.put(
            StorageKeys.storageVersionKey,
            StorageKeys.currentStorageVersion,
          ),
        ).thenThrow(Exception('Marker write failed'));

        final attempt1 = HiveLocalStorageImpl(
          hive: mockHive,
          skipFlutterInit: true,
        );
        await expectLater(
          attempt1.init(),
          throwsA(isA<StorageInitializationException>()),
        );

        when(
          () => migrationBox.put(
            StorageKeys.storageVersionKey,
            StorageKeys.currentStorageVersion,
          ),
        ).thenAnswer((_) async {});

        final attempt2 = HiveLocalStorageImpl(
          hive: mockHive,
          skipFlutterInit: true,
        );
        await attempt2.init();

        verify(
          () => migrationBox.put(
            StorageKeys.storageVersionKey,
            StorageKeys.currentStorageVersion,
          ),
        ).called(2);
      },
    );
  });
}
