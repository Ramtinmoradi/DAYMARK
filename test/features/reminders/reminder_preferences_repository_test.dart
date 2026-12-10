import 'dart:io';

import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/reminders/data/repositories/reminder_preferences_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;
  late LocalStorage storage;
  late ReminderPreferencesRepositoryImpl repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'daymark_reminder_preferences_',
    );
    Hive.init(tempDir.path);
    storage = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
    await storage.init();
    repository = ReminderPreferencesRepositoryImpl(storage);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('fresh installation defaults to 30 minutes', () async {
    final result = await repository.getSnoozeDurationMinutes();
    expect(result.valueOrNull, 30);
  });

  test('supports every configured duration and survives restart', () async {
    for (final minutes in [5, 10, 15, 30, 60]) {
      final save = await repository.saveSnoozeDurationMinutes(minutes);
      expect(save.valueOrNull, minutes);
    }

    await Hive.close();
    storage = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
    await storage.init();
    repository = ReminderPreferencesRepositoryImpl(storage);

    final result = await repository.getSnoozeDurationMinutes();
    expect(result.valueOrNull, 60);
  });

  test('invalid values do not corrupt stored settings', () async {
    final save = await repository.saveSnoozeDurationMinutes(7);
    expect(save.isFailure, isTrue);
    expect(
      await storage.readInt(
        StorageKeys.remindersBox,
        StorageKeys.snoozeDurationMinutesKey,
      ),
      isNull,
    );
  });
}
