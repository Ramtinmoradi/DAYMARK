import 'dart:io';

import 'package:daymark/core/error/exceptions.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';

class _MockHiveInterface extends Mock implements HiveInterface {}

class _MockBox extends Mock implements Box<dynamic> {}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('daymark_hive_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'persists user records across restarts and never clears v1 data',
    () async {
      final storage1 = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
      await storage1.init();

      await storage1.writeRecord(StorageKeys.tasksBox, 't_1', {
        'id': 't_1',
        'title': 'Persisted task',
      });
      await storage1.writeString(
        StorageKeys.settingsBox,
        StorageKeys.displayNameKey,
        'Samira',
      );
      await storage1.writeInt(StorageKeys.remindersBox, 'notif_id_t_1', 1001);

      await Hive.close();
      Hive.init(tempDir.path);

      // Simulate app restart / upgrade at same storage version
      final storage2 = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
      await storage2.init();

      final task = await storage2.readRecord(StorageKeys.tasksBox, 't_1');
      final name = await storage2.readString(
        StorageKeys.settingsBox,
        StorageKeys.displayNameKey,
      );
      final notifId = await storage2.readInt(
        StorageKeys.remindersBox,
        'notif_id_t_1',
      );

      expect(task?['title'], 'Persisted task');
      expect(name, 'Samira');
      expect(notifId, 1001);
    },
  );

  test(
    'marks an unversioned store without clearing existing records',
    () async {
      final tasksBox = await Hive.openBox<dynamic>(StorageKeys.tasksBox);
      await tasksBox.put('t_old', '{"id":"t_old","title":"Old task"}');
      final projectsBox = await Hive.openBox<dynamic>(StorageKeys.projectsBox);
      await projectsBox.put('p_old', '{"id":"p_old","name":"Old project"}');
      final settingsBox = await Hive.openBox<dynamic>(StorageKeys.settingsBox);
      await settingsBox.put(StorageKeys.displayNameKey, 'Existing user');
      await Hive.close();
      Hive.init(tempDir.path);

      final migratedStorage = HiveLocalStorageImpl(
        hive: Hive,
        skipFlutterInit: true,
      );
      await migratedStorage.init();

      expect(
        await migratedStorage.readRecord(StorageKeys.tasksBox, 't_old'),
        isNotNull,
      );
      expect(
        await migratedStorage.readRecord(StorageKeys.projectsBox, 'p_old'),
        isNotNull,
      );
      expect(
        await migratedStorage.readString(
          StorageKeys.settingsBox,
          StorageKeys.displayNameKey,
        ),
        'Existing user',
      );
      expect(
        await migratedStorage.readInt(
          StorageKeys.migrationBox,
          StorageKeys.storageVersionKey,
        ),
        StorageKeys.currentStorageVersion,
      );
    },
  );

  test('running migration repeatedly is idempotent', () async {
    final storage = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
    await storage.init();
    await storage.writeRecord(StorageKeys.tasksBox, 't_1', {
      'id': 't_1',
      'title': 'Survives',
    });

    await storage.init();
    await storage.init();

    expect(
      (await storage.readRecord(StorageKeys.tasksBox, 't_1'))?['title'],
      'Survives',
    );
  });

  test('migration marker failure leaves user boxes untouched', () async {
    final hive = _MockHiveInterface();
    final tasksBox = _MockBox();
    final projectsBox = _MockBox();
    final settingsBox = _MockBox();
    final remindersBox = _MockBox();
    final migrationBox = _MockBox();

    for (final box in [
      tasksBox,
      projectsBox,
      settingsBox,
      remindersBox,
      migrationBox,
    ]) {
      when(() => box.isOpen).thenReturn(true);
    }
    when(() => hive.openBox<dynamic>(StorageKeys.tasksBox))
        .thenAnswer((_) async => tasksBox);
    when(() => hive.openBox<dynamic>(StorageKeys.projectsBox))
        .thenAnswer((_) async => projectsBox);
    when(() => hive.openBox<dynamic>(StorageKeys.settingsBox))
        .thenAnswer((_) async => settingsBox);
    when(() => hive.openBox<dynamic>(StorageKeys.remindersBox))
        .thenAnswer((_) async => remindersBox);
    when(() => hive.openBox<dynamic>(StorageKeys.migrationBox))
        .thenAnswer((_) async => migrationBox);
    when(() => migrationBox.get(StorageKeys.storageVersionKey))
        .thenReturn(null);
    when(
      () => migrationBox.put(
        StorageKeys.storageVersionKey,
        StorageKeys.currentStorageVersion,
      ),
    ).thenThrow(StateError('marker write failed'));

    final storage = HiveLocalStorageImpl(hive: hive, skipFlutterInit: true);

    await expectLater(
      storage.init(),
      throwsA(isA<StorageInitializationException>()),
    );
    verifyNever(() => tasksBox.clear());
    verifyNever(() => projectsBox.clear());
    verifyNever(() => settingsBox.clear());
  });
}
