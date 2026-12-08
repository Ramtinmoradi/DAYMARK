import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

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

  Future<bool?> readBool(String boxName, String key);
  Future<void> writeBool(String boxName, String key, bool value);

  Future<String?> readString(String boxName, String key);
  Future<void> writeString(String boxName, String key, String value);
}

/// Hive-backed [LocalStorage] implementation with safe initialization,
/// one-time versioned demo-data reset migration, JSON serialization,
/// and non-destructive corruption detection.
final class HiveLocalStorageImpl implements LocalStorage {
  HiveLocalStorageImpl({HiveInterface? hive, this._skipFlutterInit = false})
    : _hive = hive ?? Hive;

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
  /// Version 1 performs a one-time destructive reset of pre-release demo data
  /// from [StorageKeys.tasksBox], [StorageKeys.projectsBox], and
  /// [StorageKeys.settingsBox]. The version marker is stored separately in
  /// [StorageKeys.migrationBox] and written only after all three boxes clear
  /// successfully, making the migration safe to retry if interrupted.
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
      await _boxes[StorageKeys.tasksBox]!.clear();
      await _boxes[StorageKeys.projectsBox]!.clear();
      await _boxes[StorageKeys.settingsBox]!.clear();
      await migrationBox.put(
        StorageKeys.storageVersionKey,
        StorageKeys.currentStorageVersion,
      );
    } catch (e) {
      throw StorageInitializationException(
        'Failed to complete one-time local data reset migration: $e',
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
}
