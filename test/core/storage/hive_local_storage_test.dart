import 'dart:io';

import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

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

  test('persists user records across restarts and never clears v1 data', () async {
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
    await storage1.writeInt(
      StorageKeys.remindersBox,
      'notif_id_t_1',
      1001,
    );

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
  });
}
