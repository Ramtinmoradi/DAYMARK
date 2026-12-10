// ignore_for_file: prefer_initializing_formals
import 'dart:convert';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../error/exceptions.dart';
import 'storage_keys.dart';

/// Abstraction over local key-value / box persistence.
abstract interface class LocalStorage {
  bool get isInitialized;
  bool get hasCorruptedData;

  Future<void> init();

  Future<List<Map<String, dynamic>>> readAllRecords(String boxName);
  Future<Map<String, dynamic>?> readRecord(String boxName, String key);
  Future<void> writeRecord(
    String boxName,
    String key,
    Map<String, dynamic> value,
  );
  Future<void> writeAllRecords(
    String boxName,
    Map<String, Map<String, dynamic>> entries,
  );
  Future<void> deleteRecord(String boxName, String key);
  Future<void> clearBox(String boxName);
  Stream<void> watchBoxChanges(String boxName);

  Future<bool?> readBool(String boxName, String key);
  Future<void> writeBool(String boxName, String key, bool value);

  Future<String?> readString(String boxName, String key);
  Future<void> writeString(String boxName, String key, String value);
  Future<Map<String, String>> readStringEntries(String boxName);

  Future<int?> readInt(String boxName, String key);
  Future<void> writeInt(String boxName, String key, int value);
  Future<Map<String, int>> readIntEntries(String boxName);
}

/// Hive-backed [LocalStorage] implementation with safe initialization,
/// one-time versioned local-data migration, JSON serialization,
/// and non-destructive corruption detection.
final class HiveLocalStorageImpl implements LocalStorage {
  HiveLocalStorageImpl({HiveInterface? hive, bool skipFlutterInit = false})
    : _hive = hive ?? Hive,
      _skipFlutterInit = skipFlutterInit;

  final HiveInterface _hive;
  final bool _skipFlutterInit;
  final Map<String, Box<dynamic>> _boxes = {};
  bool _initialized = false;
  bool _hasCorruptedData = false;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get hasCorruptedData => _hasCorruptedData;

  @override
  Future<void> init() async {
    if (_initialized) return;
    try {
      if (!_skipFlutterInit) {
        await _hive.initFlutter();
      }
      _boxes[StorageKeys.tasksBox] = await _hive.openBox<dynamic>(
        StorageKeys.tasksBox,
      );
      _boxes[StorageKeys.projectsBox] = await _hive.openBox<dynamic>(
        StorageKeys.projectsBox,
      );
      _boxes[StorageKeys.settingsBox] = await _hive.openBox<dynamic>(
        StorageKeys.settingsBox,
      );
      _boxes[StorageKeys.remindersBox] = await _hive.openBox<dynamic>(
        StorageKeys.remindersBox,
      );
      _boxes[StorageKeys.migrationBox] = await _hive.openBox<dynamic>(
        StorageKeys.migrationBox,
      );

      await _runVersionedMigrations();
      _initialized = true;
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageInitializationException(
        'Failed to initialize Hive storage: $e',
      );
    }
  }

  /// Runs one-time versioned local data migrations.
  ///
  /// Version 1 is a compatibility marker for existing local data. It never
  /// clears or rewrites user records; future migrations must migrate records
  /// individually and only advance the version after they complete.
  Future<void> _runVersionedMigrations() async {
    final migrationBox = _boxes[StorageKeys.migrationBox];
    if (migrationBox == null || !migrationBox.isOpen) {
      throw const StorageInitializationException(
        'Migration metadata box is unavailable.',
      );
    }

    final rawVersion = migrationBox.get(StorageKeys.storageVersionKey);
    final storedVersion = rawVersion is int ? rawVersion : 0;

    if (storedVersion >= StorageKeys.currentStorageVersion) {
      return;
    }

    try {
      await migrationBox.put(
        StorageKeys.storageVersionKey,
        StorageKeys.currentStorageVersion,
      );
    } catch (e) {
      throw StorageInitializationException(
        'Failed to complete local storage migration: $e',
      );
    }
  }

  Box<dynamic> _requireBox(String boxName) {
    if (!_initialized) {
      throw const StorageException('Local storage has not been initialized.');
    }
    final box = _boxes[boxName];
    if (box == null || !box.isOpen) {
      throw StorageException('Storage box "$boxName" is unavailable.');
    }
    return box;
  }

  Map<String, dynamic> _decodeEntry(dynamic raw) {
    try {
      if (raw is String) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } else if (raw is Map) {
        return Map<String, dynamic>.from(raw);
      }
      throw const CorruptedDataException('Invalid stored record format.');
    } on CorruptedDataException {
      _hasCorruptedData = true;
      rethrow;
    } catch (_) {
      _hasCorruptedData = true;
      throw const CorruptedDataException('Stored record JSON is corrupted.');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> readAllRecords(String boxName) async {
    final box = _requireBox(boxName);
    final results = <Map<String, dynamic>>[];
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw == null) continue;
      results.add(_decodeEntry(raw));
    }
    return results;
  }

  @override
  Future<Map<String, dynamic>?> readRecord(String boxName, String key) async {
    final box = _requireBox(boxName);
    final raw = box.get(key);
    if (raw == null) return null;
    return _decodeEntry(raw);
  }

  @override
  Future<void> writeRecord(
    String boxName,
    String key,
    Map<String, dynamic> value,
  ) async {
    try {
      final box = _requireBox(boxName);
      await box.put(key, jsonEncode(value));
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to write record "$key": $e');
    }
  }

  @override
  Future<void> writeAllRecords(
    String boxName,
    Map<String, Map<String, dynamic>> entries,
  ) async {
    try {
      final box = _requireBox(boxName);
      final encoded = <String, String>{
        for (final entry in entries.entries) entry.key: jsonEncode(entry.value),
      };
      await box.putAll(encoded);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to write batch records: $e');
    }
  }

  @override
  Future<void> deleteRecord(String boxName, String key) async {
    try {
      final box = _requireBox(boxName);
      await box.delete(key);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to delete record "$key": $e');
    }
  }

  @override
  Future<void> clearBox(String boxName) async {
    try {
      final box = _requireBox(boxName);
      await box.clear();
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to clear storage box "$boxName": $e');
    }
  }

  @override
  Stream<void> watchBoxChanges(String boxName) {
    final box = _requireBox(boxName);
    return box.watch().map((_) {});
  }

  @override
  Future<bool?> readBool(String boxName, String key) async {
    try {
      final box = _requireBox(boxName);
      final raw = box.get(key);
      if (raw == null) return null;
      if (raw is bool) return raw;
      throw const CorruptedDataException('Invalid boolean setting value.');
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to read setting "$key": $e');
    }
  }

  @override
  Future<void> writeBool(String boxName, String key, bool value) async {
    try {
      final box = _requireBox(boxName);
      await box.put(key, value);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to save setting "$key": $e');
    }
  }

  @override
  Future<String?> readString(String boxName, String key) async {
    try {
      final box = _requireBox(boxName);
      final raw = box.get(key);
      if (raw == null) return null;
      if (raw is String) return raw;
      throw const CorruptedDataException('Invalid string setting value.');
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to read setting "$key": $e');
    }
  }

  @override
  Future<void> writeString(String boxName, String key, String value) async {
    try {
      final box = _requireBox(boxName);
      await box.put(key, value);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to save setting "$key": $e');
    }
  }

  @override
  Future<Map<String, String>> readStringEntries(String boxName) async {
    try {
      final box = _requireBox(boxName);
      final entries = <String, String>{};
      for (final key in box.keys) {
        if (key is! String) continue;
        final raw = box.get(key);
        if (raw is String) {
          entries[key] = raw;
        }
      }
      return entries;
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to read string settings: $e');
    }
  }

  @override
  Future<int?> readInt(String boxName, String key) async {
    try {
      final box = _requireBox(boxName);
      final raw = box.get(key);
      if (raw == null) return null;
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      throw const CorruptedDataException('Invalid integer setting value.');
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to read setting "$key": $e');
    }
  }

  @override
  Future<void> writeInt(String boxName, String key, int value) async {
    try {
      final box = _requireBox(boxName);
      await box.put(key, value);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to save setting "$key": $e');
    }
  }

  @override
  Future<Map<String, int>> readIntEntries(String boxName) async {
    try {
      final box = _requireBox(boxName);
      final entries = <String, int>{};
      for (final key in box.keys) {
        if (key is! String) continue;
        final raw = box.get(key);
        if (raw is int) {
          entries[key] = raw;
        } else if (raw is num) {
          entries[key] = raw.toInt();
        }
      }
      return entries;
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to read integer settings: $e');
    }
  }
}
