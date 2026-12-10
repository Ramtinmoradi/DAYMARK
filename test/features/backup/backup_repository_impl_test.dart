import 'dart:convert';
import 'dart:io';

import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:daymark/features/reminders/data/repositories/reminder_preferences_repository_impl.dart';
import 'package:daymark/features/reminders/domain/repositories/reminder_preferences_repository.dart';
import 'package:daymark/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';

class _MockReminderRepository extends Mock implements ReminderRepository {}

class _MockReminderPreferencesRepository extends Mock
    implements ReminderPreferencesRepository {}

class _MockLocalStorage extends Mock implements LocalStorage {}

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
      reminderPreferencesRepository: ReminderPreferencesRepositoryImpl(storage),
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
    await storage.writeInt(
      StorageKeys.remindersBox,
      StorageKeys.snoozeDurationMinutesKey,
      15,
    );

    final exportRes = await backupRepo.exportBackupJson();
    expect(exportRes.isSuccess, isTrue);

    final decoded = jsonDecode(exportRes.valueOrNull!) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], 1);
    expect((decoded['tasks'] as List).length, 1);
    expect((decoded['projects'] as List).length, 1);
    expect((decoded['settings'] as Map)['displayName'], 'Nadia');
    expect((decoded['settings'] as Map)['snoozeDurationMinutes'], 15);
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

  test(
    'rejects unsupported schema versions and missing required fields',
    () async {
      final unsupported = await backupRepo.validateBackupJson(
        jsonEncode({
          'app': 'DAYMARK',
          'schemaVersion': 2,
          'exportedAt': '2026-12-10T12:00:00Z',
          'tasks': <dynamic>[],
          'projects': <dynamic>[],
          'settings': {
            'displayName': null,
            'hasCompletedOnboarding': true,
            'languageCode': 'en',
          },
        }),
      );
      final missingSettings = await backupRepo.validateBackupJson(
        jsonEncode({
          'app': 'DAYMARK',
          'schemaVersion': 1,
          'exportedAt': '2026-12-10T12:00:00Z',
          'tasks': <dynamic>[],
          'projects': <dynamic>[],
          'settings': {'displayName': null, 'languageCode': 'en'},
        }),
      );
      final invalidSnooze = await backupRepo.validateBackupJson(
        jsonEncode({
          'app': 'DAYMARK',
          'schemaVersion': 1,
          'exportedAt': '2026-12-10T12:00:00Z',
          'tasks': <dynamic>[],
          'projects': <dynamic>[],
          'settings': {
            'displayName': null,
            'hasCompletedOnboarding': true,
            'languageCode': 'en',
            'snoozeDurationMinutes': 7,
          },
        }),
      );

      expect(unsupported.isFailure, isTrue);
      expect(missingSettings.isFailure, isTrue);
      expect(invalidSnooze.isFailure, isTrue);
    },
  );

  test(
    'importBackupJson replaces local boxes and reconciles reminders',
    () async {
      await storage.writeInt(
        StorageKeys.remindersBox,
        StorageKeys.snoozeDurationMinutesKey,
        15,
      );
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
        'app': 'DAYMARK',
        'schemaVersion': 1,
        'exportedAt': '2026-12-10T12:00:00Z',
        'projects': [
          {
            'id': 'p_new',
            'name': 'Health',
            'category': 'internal',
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
      expect(
        importRes.isSuccess,
        isTrue,
        reason: importRes.failureOrNull?.message,
      );
      expect(importRes.valueOrNull?.taskCount, 1);
      expect(importRes.valueOrNull?.projectCount, 1);
      expect(importRes.valueOrNull?.reconciledReminderCount, 1);
      expect(importRes.valueOrNull?.languageCode, 'fa');

      expect(await storage.readRecord(StorageKeys.tasksBox, 't_old'), isNull);
      expect(
        await storage.readRecord(StorageKeys.tasksBox, 't_new'),
        isNotNull,
      );
      expect(
        await storage.readString(
          StorageKeys.settingsBox,
          StorageKeys.displayNameKey,
        ),
        'Sina',
      );
      expect(
        await storage.readInt(
          StorageKeys.remindersBox,
          StorageKeys.snoozeDurationMinutesKey,
        ),
        15,
      );
      verify(() => reminderRepo.reconcileAllReminders(any(), localeCode: 'fa'))
          .called(1);
    },
  );

  test('rejects tasks that reference missing projects', () async {
    final rawJson = jsonEncode({
      'app': 'DAYMARK',
      'schemaVersion': 1,
      'exportedAt': '2026-12-10T12:00:00Z',
      'projects': <dynamic>[],
      'tasks': [
        {
          'id': 't_1',
          'title': 'Orphan',
          'description': '',
          'projectId': 'missing',
          'priority': 'high',
          'status': 'active',
          'dueDate': '2026-12-12',
          'dueTime': '10:00',
          'reminderEnabled': false,
          'reminderOffsetMinutes': 30,
          'createdAt': '2026-12-10',
          'updatedAt': '2026-12-10',
          'subtasks': <dynamic>[],
        },
      ],
      'settings': {
        'displayName': null,
        'hasCompletedOnboarding': true,
        'languageCode': 'en',
      },
    });

    final result = await backupRepo.validateBackupJson(rawJson);

    expect(result.isFailure, isTrue);
    expect(
      (result.failureOrNull as BackupValidationFailure).code,
      'backup_invalid_relationship',
    );
  });

  test('preserves settings not owned by the backup schema', () async {
    await storage.writeString(
      StorageKeys.settingsBox,
      'future_setting',
      'keep-me',
    );
    final rawJson = jsonEncode({
      'app': 'DAYMARK',
      'schemaVersion': 1,
      'exportedAt': '2026-12-10T12:00:00Z',
      'projects': <dynamic>[],
      'tasks': <dynamic>[],
      'settings': {
        'displayName': 'New name',
        'hasCompletedOnboarding': true,
        'languageCode': 'en',
      },
    });

    final result = await backupRepo.importBackupJson(rawJson);

    expect(result.isSuccess, isTrue);
    expect(
      await storage.readString(StorageKeys.settingsBox, 'future_setting'),
      'keep-me',
    );
  });

  test('rolls back tasks and settings when reconciliation fails', () async {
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
    await storage.writeString(
      StorageKeys.settingsBox,
      StorageKeys.displayNameKey,
      'Old name',
    );
    when(
      () => reminderRepo.reconcileAllReminders(
        any(),
        localeCode: any(named: 'localeCode'),
      ),
    ).thenAnswer(
      (_) async =>
          const ResultFailure(ReminderFailure('Reconciliation failed')),
    );
    final rawJson = jsonEncode({
      'app': 'DAYMARK',
      'schemaVersion': 1,
      'exportedAt': '2026-12-10T12:00:00Z',
      'projects': <dynamic>[],
      'tasks': <dynamic>[],
      'settings': {
        'displayName': 'New name',
        'hasCompletedOnboarding': true,
        'languageCode': 'en',
      },
    });

    final result = await backupRepo.importBackupJson(rawJson);

    expect(result.isFailure, isTrue);
    expect(
      (await storage.readRecord(StorageKeys.tasksBox, 't_old'))?['title'],
      'Old Task',
    );
    expect(
      await storage.readString(
        StorageKeys.settingsBox,
        StorageKeys.displayNameKey,
      ),
      'Old name',
    );
  });

  test('reports original and rollback failures', () async {
    final failingStorage = _MockLocalStorage();
    final failingReminderRepo = _MockReminderRepository();
    final failingPreferencesRepo = _MockReminderPreferencesRepository();
    final failingBackupRepo = BackupRepositoryImpl(
      storage: failingStorage,
      reminderRepository: failingReminderRepo,
      reminderPreferencesRepository: failingPreferencesRepo,
      nowProvider: () => DateTime.utc(2026, 12, 10, 12, 0),
    );
    when(() => failingStorage.readAllRecords(any()))
        .thenAnswer((_) async => const <Map<String, dynamic>>[]);
    when(() => failingStorage.readString(any(), any()))
        .thenAnswer((_) async => null);
    when(() => failingStorage.readBool(any(), any()))
        .thenAnswer((_) async => null);
    when(() => failingStorage.readInt(any(), any()))
        .thenAnswer((_) async => null);
    when(() => failingStorage.readStringEntries(any()))
        .thenAnswer((_) async => const <String, String>{});
    var clearCount = 0;
    when(() => failingStorage.clearBox(any())).thenAnswer((_) async {
      clearCount++;
      if (clearCount == 3) {
        throw StateError('Rollback failed');
      }
    });
    when(() => failingStorage.writeAllRecords(any(), any()))
        .thenAnswer((_) async {});
    when(() => failingStorage.writeString(any(), any(), any()))
        .thenAnswer((_) async {});
    when(() => failingStorage.writeBool(any(), any(), any()))
        .thenAnswer((_) async {});
    when(() => failingStorage.deleteRecord(any(), any()))
        .thenAnswer((_) async {});
    when(
      () => failingReminderRepo.reconcileAllReminders(
        any(),
        localeCode: any(named: 'localeCode'),
      ),
    ).thenAnswer(
      (_) async =>
          const ResultFailure(ReminderFailure('Original restore failure')),
    );
    final rawJson = jsonEncode({
      'app': 'DAYMARK',
      'schemaVersion': 1,
      'exportedAt': '2026-12-10T12:00:00Z',
      'projects': <dynamic>[],
      'tasks': <dynamic>[],
      'settings': {
        'displayName': null,
        'hasCompletedOnboarding': true,
        'languageCode': 'en',
      },
    });

    final result = await failingBackupRepo.importBackupJson(rawJson);

    expect(result.isFailure, isTrue);
    final failure = result.failureOrNull! as BackupRestoreFailure;
    expect(failure.originalMessage, contains('Original restore failure'));
    expect(failure.rollbackMessage, contains('Rollback failed'));
  });
}
