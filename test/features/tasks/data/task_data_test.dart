import 'package:daymark/core/error/exceptions.dart';
import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/tasks/data/datasources/task_local_datasource_impl.dart';
import 'package:daymark/features/tasks/data/models/task_model.dart';
import 'package:daymark/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter_test/flutter_test.dart';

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
}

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

  test('TaskLocalDataSourceImpl seeds only once on initial empty launch', () async {
    final storage = InMemoryLocalStorage();
    final ds = TaskLocalDataSourceImpl(storage);

    final firstLoad = await ds.getAllTasks();
    expect(firstLoad.length, 8);
    expect(storage.bools[StorageKeys.settingsBox]?[StorageKeys.seededKey], isTrue);

    await ds.deleteTask('t1');
    final secondLoad = await ds.getAllTasks();
    expect(secondLoad.length, 7);
  });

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
}
