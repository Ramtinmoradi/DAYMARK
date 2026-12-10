import 'dart:convert';
import 'dart:io';

import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:daymark/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';

class _MockReminderRepository extends Mock implements ReminderRepository {}

void main() {
  late Directory tempDir;
  late LocalStorage storage;
  late _MockReminderRepository reminderRepo;
  late BackupRepositoryImpl backupRepo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('daymark_backup_test_');
    Hive.init(tempDir.path);
    storage = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
    await storage.init();
    reminderRepo = _MockReminderRepository();

    when(
      () => reminderRepo.reconcileAllReminders(
        any(),
        localeCode: any(named: 'localeCode'),
      ),
    ).thenAnswer((_) async => const Success(1));

    backupRepo = BackupRepositoryImpl(
      storage: storage,
      reminderRepository: reminderRepo,
      nowProvider: () => DateTime.utc(2026, 12, 10, 12, 0),
    );
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('exports tasks, projects, and settings while excluding internal metadata boxes', () async {
    await storage.writeRecord(StorageKeys.projectsBox, 'p_1', {
      'id': 'p_1',
      'name': 'Personal',
      'category': 'personal',
      'dueDate': null,
      'createdAt': '2026-12-10',
    });
    await storage.writeRecord(StorageKeys.tasksBox, 't_1', {
      'id': 't_1',
      'title': 'Backup me',
      'description': '',
      'projectId': 'p_1',
      'priority': 'high',
      'status': 'active',
      'dueDate': '2026-12-12',
      'dueTime': '10:00',
      'reminderEnabled': true,
      'reminderOffsetMinutes': 30,
      'createdAt': '2026-12-10',
      'updatedAt': '2026-12-10',
      'subtasks': <Map<String, dynamic>>[],
    });
    await storage.writeString(
      StorageKeys.settingsBox,
      StorageKeys.displayNameKey,
      'Nadia',
    );
    await storage.writeInt(
      StorageKeys.remindersBox,
      StorageKeys.nextNotificationIdKey,
      500,
    );

    final exportRes = await backupRepo.exportBackupJson();
    expect(exportRes.isSuccess, isTrue);

    final decoded = jsonDecode(exportRes.valueOrNull!) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], 1);
    expect((decoded['tasks'] as List).length, 1);
    expect((decoded['projects'] as List).length, 1);
    expect((decoded['settings'] as Map)['displayName'], 'Nadia');
    expect(decoded.containsKey('reminders'), isFalse);
    expect(decoded.containsKey('migration'), isFalse);
  });

  test('validateBackupJson rejects invalid JSON and duplicate IDs', () async {
    final badJson = await backupRepo.validateBackupJson('{not valid');
    expect(badJson.isFailure, isTrue);

    final duplicateIds = jsonEncode({
      'schemaVersion': 1,
      'tasks': [
        {
          'id': 't_dup',
          'title': 'A',
          'priority': 'high',
          'status': 'active',
          'dueDate': '2026-12-12',
          'dueTime': '10:00',
          'createdAt': '2026-12-10',
          'updatedAt': '2026-12-10',
          'subtasks': <dynamic>[],
        },
        {
          'id': 't_dup',
          'title': 'B',
          'priority': 'low',
          'status': 'active',
          'dueDate': '2026-12-13',
          'dueTime': '11:00',
          'createdAt': '2026-12-10',
          'updatedAt': '2026-12-10',
          'subtasks': <dynamic>[],
        },
      ],
      'projects': <dynamic>[],
    });

    final dupRes = await backupRepo.validateBackupJson(duplicateIds);
    expect(dupRes.isFailure, isTrue);
  });

  test('importBackupJson replaces local boxes and reconciles reminders', () async {
    await storage.writeRecord(StorageKeys.tasksBox, 't_old', {
      'id': 't_old',
      'title': 'Old Task',
      'description': '',
      'projectId': null,
      'priority': 'low',
      'status': 'active',
      'dueDate': '2026-12-11',
      'dueTime': '09:00',
      'reminderEnabled': false,
      'reminderOffsetMinutes': 30,
      'createdAt': '2026-12-10',
      'updatedAt': '2026-12-10',
      'subtasks': <dynamic>[],
    });

    final incomingJson = jsonEncode({
      'schemaVersion': 1,
      'exportedAt': '2026-12-10T12:00:00Z',
      'projects': [
        {
          'id': 'p_new',
          'name': 'Health',
          'category': 'health',
          'dueDate': null,
          'createdAt': '2026-12-10',
        },
      ],
      'tasks': [
        {
          'id': 't_new',
          'title': 'Morning Run',
          'description': '',
          'projectId': 'p_new',
          'priority': 'medium',
          'status': 'active',
          'dueDate': '2026-12-15',
          'dueTime': '07:30',
          'reminderEnabled': true,
          'reminderOffsetMinutes': 15,
          'createdAt': '2026-12-10',
          'updatedAt': '2026-12-10',
          'subtasks': <dynamic>[],
        },
      ],
      'settings': {
        'displayName': 'Sina',
        'hasCompletedOnboarding': true,
        'languageCode': 'fa',
      },
    });

    final importRes = await backupRepo.importBackupJson(incomingJson);
    expect(importRes.isSuccess, isTrue);
    expect(importRes.valueOrNull?.taskCount, 1);
    expect(importRes.valueOrNull?.projectCount, 1);
    expect(importRes.valueOrNull?.reconciledReminderCount, 1);
    expect(importRes.valueOrNull?.languageCode, 'fa');

    expect(await storage.readRecord(StorageKeys.tasksBox, 't_old'), isNull);
    expect(await storage.readRecord(StorageKeys.tasksBox, 't_new'), isNotNull);
    expect(
      await storage.readString(
        StorageKeys.settingsBox,
        StorageKeys.displayNameKey,
      ),
      'Sina',
    );
    verify(
      () => reminderRepo.reconcileAllReminders(any(), localeCode: 'fa'),
    ).called(1);
  });
}
