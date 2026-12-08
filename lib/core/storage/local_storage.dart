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
}

/// Hive-backed [LocalStorage] implementation with safe initialization,
/// JSON serialization, and non-destructive corruption detection.
final class HiveLocalStorageImpl implements LocalStorage {
  HiveLocalStorageImpl({HiveInterface? hive}) : _hive = hive ?? Hive;

  final HiveInterface _hive;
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
      await _hive.initFlutter();
      _boxes[StorageKeys.tasksBox] =
          await _hive.openBox<dynamic>(StorageKeys.tasksBox);
      _boxes[StorageKeys.projectsBox] =
          await _hive.openBox<dynamic>(StorageKeys.projectsBox);
      _boxes[StorageKeys.settingsBox] =
          await _hive.openBox<dynamic>(StorageKeys.settingsBox);
      _initialized = true;
    } catch (e) {
      throw StorageInitializationException(
        'Failed to initialize Hive storage: $e',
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
}
