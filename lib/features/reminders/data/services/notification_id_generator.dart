import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';

/// Assigns and persists deterministic, collision-free 32-bit positive integer
/// notification IDs per task ID in Hive.
class NotificationIdGenerator {
  NotificationIdGenerator(this._storage);

  static const String _keyPrefix = 'notif_id_';
  static const int _initialCounter = 1000;
  static const int _maxInt32 = 2147483647;

  final LocalStorage _storage;

  Future<int> getOrCreateId(String taskId) async {
    final storageKey = '$_keyPrefix$taskId';
    final existing = await _storage.readInt(
      StorageKeys.remindersBox,
      storageKey,
    );
    if (existing != null && existing > 0) {
      return existing;
    }

    var nextId =
        await _storage.readInt(
          StorageKeys.remindersBox,
          StorageKeys.nextNotificationIdKey,
        ) ??
        _initialCounter;
    if (nextId <= 0 || nextId >= _maxInt32) {
      nextId = _initialCounter;
    }

    await _storage.writeInt(StorageKeys.remindersBox, storageKey, nextId);
    await _storage.writeInt(
      StorageKeys.remindersBox,
      StorageKeys.nextNotificationIdKey,
      nextId + 1,
    );
    return nextId;
  }

  Future<int?> getExistingId(String taskId) async {
    return _storage.readInt(StorageKeys.remindersBox, '$_keyPrefix$taskId');
  }

  Future<void> removeId(String taskId) async {
    await _storage.deleteRecord(
      StorageKeys.remindersBox,
      '$_keyPrefix$taskId',
    );
  }
}
