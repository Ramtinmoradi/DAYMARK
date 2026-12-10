import 'dart:io';

import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/reminders/data/services/notification_id_generator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;
  late LocalStorage storage;
  late NotificationIdGenerator generator;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('daymark_notif_id_');
    Hive.init(tempDir.path);
    storage = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
    await storage.init();
    generator = NotificationIdGenerator(storage);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('assigns stable, unique, positive 32-bit IDs per task', () async {
    final idA1 = await generator.getOrCreateId('task_a');
    final idB = await generator.getOrCreateId('task_b');
    final idA2 = await generator.getOrCreateId('task_a');

    expect(idA1, greaterThan(0));
    expect(idB, greaterThan(0));
    expect(idA1, isNot(idB));
    expect(idA2, idA1);

    await generator.removeId('task_a');
    expect(await generator.getExistingId('task_a'), isNull);
  });

  test('allocates unique IDs concurrently', () async {
    final ids = await Future.wait(
      List.generate(25, (index) => generator.getOrCreateId('task_$index')),
    );

    expect(ids.toSet().length, ids.length);
    expect(ids.every((id) => id > 0 && id <= 2147483647), isTrue);
  });

  test('skips persisted collisions and wraps safely at the boundary', () async {
    await storage.writeInt(StorageKeys.remindersBox, 'notif_id_existing', 1000);
    await storage.writeInt(
      StorageKeys.remindersBox,
      StorageKeys.nextNotificationIdKey,
      1000,
    );

    final id = await generator.getOrCreateId('task_new');

    expect(id, 1001);
    await storage.writeInt(
      StorageKeys.remindersBox,
      'notif_id_max',
      2147483647,
    );
    await storage.writeInt(
      StorageKeys.remindersBox,
      StorageKeys.nextNotificationIdKey,
      2147483647,
    );

    final wrappedId = await generator.getOrCreateId('task_wrapped');

    expect(wrappedId, 1002);
  });

  test(
    'persists IDs across generator instances and cancellation uses the same ID',
    () async {
      final firstGenerator = NotificationIdGenerator(storage);
      final id = await firstGenerator.getOrCreateId('task_a');
      final restartedGenerator = NotificationIdGenerator(storage);

      expect(await restartedGenerator.getExistingId('task_a'), id);
      await restartedGenerator.removeId('task_a');
      expect(await restartedGenerator.getExistingId('task_a'), isNull);
    },
  );
}
