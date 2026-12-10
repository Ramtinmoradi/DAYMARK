import 'dart:io';

import 'package:daymark/core/storage/local_storage.dart';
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
}
