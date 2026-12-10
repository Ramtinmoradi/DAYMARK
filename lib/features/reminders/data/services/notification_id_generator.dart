import 'dart:async';

import '../../../../core/error/exceptions.dart';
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
  Future<void> _allocationQueue = Future<void>.value();

  Future<int> getOrCreateId(String taskId) async {
    return _serialized(() async {
      final storageKey = '$_keyPrefix$taskId';
      final existing = await _storage.readInt(
        StorageKeys.remindersBox,
        storageKey,
      );
      if (_isValidId(existing)) {
        return existing!;
      }

      final entries = await _storage.readIntEntries(StorageKeys.remindersBox);
      final usedIds = entries.entries
          .where((entry) => entry.key.startsWith(_keyPrefix))
          .map((entry) => entry.value)
          .where(_isValidId)
          .toSet();
      var nextId =
          entries[StorageKeys.nextNotificationIdKey] ?? _initialCounter;
      if (!_isValidId(nextId)) {
        nextId = _initialCounter;
      }

      var candidate = nextId;
      var searchedFromStart = false;
      while (usedIds.contains(candidate)) {
        if (candidate >= _maxInt32) {
          if (searchedFromStart) {
            throw const StorageException(
              'No available notification IDs remain.',
            );
          }
          candidate = _initialCounter;
          searchedFromStart = true;
        } else {
          candidate++;
        }
      }

      await _storage.writeInt(StorageKeys.remindersBox, storageKey, candidate);
      await _storage.writeInt(
        StorageKeys.remindersBox,
        StorageKeys.nextNotificationIdKey,
        candidate >= _maxInt32 ? _initialCounter : candidate + 1,
      );
      return candidate;
    });
  }

  Future<int?> getExistingId(String taskId) async {
    final id = await _storage.readInt(
      StorageKeys.remindersBox,
      '$_keyPrefix$taskId',
    );
    return _isValidId(id) ? id : null;
  }

  Future<void> removeId(String taskId) async {
    await _serialized(() async {
      await _storage.deleteRecord(
        StorageKeys.remindersBox,
        '$_keyPrefix$taskId',
      );
    });
  }

  Future<void> removeIdsNotIn(Set<int> retainedIds) async {
    await _serialized(() async {
      final entries = await _storage.readIntEntries(StorageKeys.remindersBox);
      for (final entry in entries.entries) {
        if (entry.key.startsWith(_keyPrefix) &&
            !retainedIds.contains(entry.value)) {
          await _storage.deleteRecord(StorageKeys.remindersBox, entry.key);
        }
      }
    });
  }

  Future<T> _serialized<T>(Future<T> Function() action) async {
    final previous = _allocationQueue;
    final current = Completer<void>();
    _allocationQueue = current.future;
    await previous;
    try {
      return await action();
    } finally {
      current.complete();
    }
  }

  bool _isValidId(int? value) =>
      value != null && value > 0 && value <= _maxInt32;
}
