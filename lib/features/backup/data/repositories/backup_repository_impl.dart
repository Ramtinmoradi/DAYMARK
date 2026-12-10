// ignore_for_file: prefer_initializing_formals
import 'dart:convert';

import '../../../../config/app_build_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../projects/data/models/project_model.dart';
import '../../../projects/domain/enums/project_category.dart';
import '../../../reminders/domain/repositories/reminder_preferences_repository.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../../../tasks/data/models/task_model.dart';
import '../../../tasks/domain/enums/task_priority.dart';
import '../../../tasks/domain/enums/task_status.dart';
import '../../domain/entities/backup_import_summary.dart';
import '../../domain/repositories/backup_repository.dart';

class _ParsedBackup {
  const _ParsedBackup({
    required this.schemaVersion,
    required this.exportedAtIso,
    required this.tasks,
    required this.projects,
    required this.displayName,
    required this.hasCompletedOnboarding,
    required this.languageCode,
    required this.acknowledgedUpcomingSignature,
    required this.snoozeDurationMinutes,
  });

  final int schemaVersion;
  final String exportedAtIso;
  final List<TaskModel> tasks;
  final List<ProjectModel> projects;
  final String? displayName;
  final bool? hasCompletedOnboarding;
  final String? languageCode;
  final String? acknowledgedUpcomingSignature;
  final int? snoozeDurationMinutes;
}

class _SettingSnapshot {
  const _SettingSnapshot({required this.exists, required this.value});

  final bool exists;
  final Object? value;
}

class _BackupSnapshot {
  const _BackupSnapshot({
    required this.tasks,
    required this.projects,
    required this.settings,
    required this.snoozeEntries,
  });

  final List<Map<String, dynamic>> tasks;
  final List<Map<String, dynamic>> projects;
  final Map<String, _SettingSnapshot> settings;
  final Map<String, String> snoozeEntries;
}

class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl({
    required LocalStorage storage,
    required ReminderRepository reminderRepository,
    required ReminderPreferencesRepository reminderPreferencesRepository,
    DateTime Function()? nowProvider,
  }) : _storage = storage,
       _reminderRepository = reminderRepository,
       _preferencesRepository = reminderPreferencesRepository,
       _nowProvider = nowProvider ?? DateTime.now;

  final LocalStorage _storage;
  final ReminderRepository _reminderRepository;
  final ReminderPreferencesRepository _preferencesRepository;
  final DateTime Function() _nowProvider;

  @override
  Future<Result<String>> exportBackupJson() async {
    try {
      final rawTasks = await _storage.readAllRecords(StorageKeys.tasksBox);
      final rawProjects = await _storage.readAllRecords(
        StorageKeys.projectsBox,
      );

      final displayName = await _storage.readString(
        StorageKeys.settingsBox,
        StorageKeys.displayNameKey,
      );
      final onboardingCompleted = await _storage.readBool(
        StorageKeys.settingsBox,
        StorageKeys.profileOnboardingCompletedKey,
      );
      final languageCode = await _storage.readString(
        StorageKeys.settingsBox,
        StorageKeys.appLanguageCodeKey,
      );
      final acknowledgedSignature = await _storage.readString(
        StorageKeys.settingsBox,
        StorageKeys.acknowledgedUpcomingSignatureKey,
      );
      final snoozeDuration = await _storage.readInt(
        StorageKeys.remindersBox,
        StorageKeys.snoozeDurationMinutesKey,
      );

      final payload = <String, dynamic>{
        'app': AppConstants.appName,
        'schemaVersion': AppConstants.backupSchemaVersion,
        'exportedAt': _nowProvider().toUtc().toIso8601String(),
        'tasks': rawTasks,
        'projects': rawProjects,
        'settings': {
          'displayName': displayName,
          'hasCompletedOnboarding': onboardingCompleted ?? false,
          'languageCode':
              languageCode ?? AppBuildConfig.resolveDefaultLanguageCode(),
          'acknowledgedUpcomingSignature': acknowledgedSignature,
          'snoozeDurationMinutes': snoozeDuration,
        },
      };

      const encoder = JsonEncoder.withIndent('  ');
      return Success(encoder.convert(payload));
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<BackupPreview>> validateBackupJson(String rawJson) async {
    final parsed = _parseAndValidate(rawJson);
    return parsed.fold(
      onFailure: ResultFailure.new,
      onSuccess: (data) => Success(
        BackupPreview(
          schemaVersion: data.schemaVersion,
          exportedAtIso: data.exportedAtIso,
          taskCount: data.tasks.length,
          projectCount: data.projects.length,
        ),
      ),
    );
  }

  @override
  Future<Result<BackupImportSummary>> importBackupJson(String rawJson) async {
    final parsedResult = _parseAndValidate(rawJson);
    if (parsedResult.isFailure) {
      return ResultFailure(parsedResult.failureOrNull!);
    }
    final data = parsedResult.valueOrNull!;

    late final _BackupSnapshot snapshot;
    try {
      snapshot = await _captureSnapshot();
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }

    try {
      await _storage.clearBox(StorageKeys.tasksBox);
      await _storage.clearBox(StorageKeys.projectsBox);

      if (data.projects.isNotEmpty) {
        await _storage.writeAllRecords(StorageKeys.projectsBox, {
          for (final p in data.projects) p.id: p.toJson(),
        });
      }

      if (data.tasks.isNotEmpty) {
        await _storage.writeAllRecords(StorageKeys.tasksBox, {
          for (final t in data.tasks) t.id: t.toJson(),
        });
      }

      if (data.displayName != null && data.displayName!.trim().isNotEmpty) {
        await _storage.writeString(
          StorageKeys.settingsBox,
          StorageKeys.displayNameKey,
          data.displayName!.trim(),
        );
      }
      if (data.hasCompletedOnboarding != null) {
        await _storage.writeBool(
          StorageKeys.settingsBox,
          StorageKeys.profileOnboardingCompletedKey,
          data.hasCompletedOnboarding!,
        );
      }
      final resolvedLanguage =
          data.languageCode ?? AppBuildConfig.resolveDefaultLanguageCode();
      await _storage.writeString(
        StorageKeys.settingsBox,
        StorageKeys.appLanguageCodeKey,
        resolvedLanguage,
      );
      if (data.acknowledgedUpcomingSignature != null) {
        await _storage.writeString(
          StorageKeys.settingsBox,
          StorageKeys.acknowledgedUpcomingSignatureKey,
          data.acknowledgedUpcomingSignature!,
        );
      }
      if (data.snoozeDurationMinutes != null) {
        final preferenceResult = await _preferencesRepository
            .saveSnoozeDurationMinutes(data.snoozeDurationMinutes!);
        if (preferenceResult.isFailure) {
          throw preferenceResult.failureOrNull!;
        }
      }

      final taskEntities = data.tasks.map((m) => m.toEntity()).toList();
      final reconcileResult = await _reminderRepository.reconcileAllReminders(
        taskEntities,
        localeCode: resolvedLanguage,
      );
      if (reconcileResult.isFailure) {
        throw reconcileResult.failureOrNull!;
      }

      return Success(
        BackupImportSummary(
          taskCount: data.tasks.length,
          projectCount: data.projects.length,
          reconciledReminderCount: reconcileResult.valueOrNull!,
          languageCode: resolvedLanguage,
          displayName: data.displayName,
        ),
      );
    } catch (e) {
      try {
        await _restoreSnapshot(snapshot);
        await _restorePreviousReminders(snapshot);
      } catch (rollbackError) {
        return ResultFailure(
          BackupRestoreFailure(
            originalMessage: _failureMessage(e),
            rollbackMessage: _failureMessage(rollbackError),
          ),
        );
      }

      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  Future<_BackupSnapshot> _captureSnapshot() async {
    final displayName = await _storage.readString(
      StorageKeys.settingsBox,
      StorageKeys.displayNameKey,
    );
    final onboarding = await _storage.readBool(
      StorageKeys.settingsBox,
      StorageKeys.profileOnboardingCompletedKey,
    );
    final language = await _storage.readString(
      StorageKeys.settingsBox,
      StorageKeys.appLanguageCodeKey,
    );
    final signature = await _storage.readString(
      StorageKeys.settingsBox,
      StorageKeys.acknowledgedUpcomingSignatureKey,
    );
    final snoozeDuration = await _storage.readInt(
      StorageKeys.remindersBox,
      StorageKeys.snoozeDurationMinutesKey,
    );
    final reminderEntries = await _storage.readStringEntries(
      StorageKeys.remindersBox,
    );

    return _BackupSnapshot(
      tasks: await _storage.readAllRecords(StorageKeys.tasksBox),
      projects: await _storage.readAllRecords(StorageKeys.projectsBox),
      settings: {
        StorageKeys.displayNameKey: _SettingSnapshot(
          exists: displayName != null,
          value: displayName,
        ),
        StorageKeys.profileOnboardingCompletedKey: _SettingSnapshot(
          exists: onboarding != null,
          value: onboarding,
        ),
        StorageKeys.appLanguageCodeKey: _SettingSnapshot(
          exists: language != null,
          value: language,
        ),
        StorageKeys.acknowledgedUpcomingSignatureKey: _SettingSnapshot(
          exists: signature != null,
          value: signature,
        ),
        StorageKeys.snoozeDurationMinutesKey: _SettingSnapshot(
          exists: snoozeDuration != null,
          value: snoozeDuration,
        ),
      },
      snoozeEntries: {
        for (final entry in reminderEntries.entries)
          if (entry.key.startsWith(StorageKeys.snoozeDeadlinePrefix))
            entry.key: entry.value,
      },
    );
  }

  Future<void> _restoreSnapshot(_BackupSnapshot snapshot) async {
    await _storage.clearBox(StorageKeys.tasksBox);
    await _storage.clearBox(StorageKeys.projectsBox);
    if (snapshot.tasks.isNotEmpty) {
      await _storage.writeAllRecords(StorageKeys.tasksBox, {
        for (final task in snapshot.tasks)
          if (task['id'] != null) task['id'].toString(): task,
      });
    }
    if (snapshot.projects.isNotEmpty) {
      await _storage.writeAllRecords(StorageKeys.projectsBox, {
        for (final project in snapshot.projects)
          if (project['id'] != null) project['id'].toString(): project,
      });
    }

    for (final entry in snapshot.settings.entries) {
      final setting = entry.value;
      if (!setting.exists) {
        await _storage.deleteRecord(
          entry.key == StorageKeys.snoozeDurationMinutesKey
              ? StorageKeys.remindersBox
              : StorageKeys.settingsBox,
          entry.key,
        );
        continue;
      }
      switch (entry.key) {
        case StorageKeys.displayNameKey:
        case StorageKeys.appLanguageCodeKey:
        case StorageKeys.acknowledgedUpcomingSignatureKey:
          await _storage.writeString(
            StorageKeys.settingsBox,
            entry.key,
            setting.value as String,
          );
        case StorageKeys.profileOnboardingCompletedKey:
          await _storage.writeBool(
            StorageKeys.settingsBox,
            entry.key,
            setting.value as bool,
          );
        case StorageKeys.snoozeDurationMinutesKey:
          await _storage.writeInt(
            StorageKeys.remindersBox,
            entry.key,
            setting.value as int,
          );
      }
    }

    final reminderEntries = await _storage.readStringEntries(
      StorageKeys.remindersBox,
    );
    for (final entry in reminderEntries.entries) {
      if (entry.key.startsWith(StorageKeys.snoozeDeadlinePrefix)) {
        await _storage.deleteRecord(StorageKeys.remindersBox, entry.key);
      }
    }
    for (final entry in snapshot.snoozeEntries.entries) {
      await _storage.writeString(
        StorageKeys.remindersBox,
        entry.key,
        entry.value,
      );
    }
  }

  Future<void> _restorePreviousReminders(_BackupSnapshot snapshot) async {
    final tasks = snapshot.tasks
        .map((record) => TaskModel.fromJson(record).toEntity())
        .toList();
    final language =
        snapshot.settings[StorageKeys.appLanguageCodeKey]?.value as String? ??
        AppBuildConfig.resolveDefaultLanguageCode();
    final result = await _reminderRepository.reconcileAllReminders(
      tasks,
      localeCode: language,
    );
    if (result.isFailure) {
      throw result.failureOrNull!;
    }
  }

  String _failureMessage(Object error) {
    if (error is Failure) return error.message;
    return error.toString();
  }

  Result<_ParsedBackup> _parseAndValidate(String rawJson) {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      return const ResultFailure(
        BackupValidationFailure('Backup JSON is empty.', code: 'backup_empty'),
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      return const ResultFailure(
        BackupValidationFailure(
          'Invalid JSON syntax.',
          code: 'backup_invalid_json',
        ),
      );
    }

    if (decoded is! Map) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup root must be a JSON object.',
          code: 'backup_invalid_root',
        ),
      );
    }

    final map = Map<String, dynamic>.from(decoded);
    if (map['app'] != AppConstants.appName) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup belongs to an unsupported application.',
          code: 'backup_invalid_app',
        ),
      );
    }
    final rawVersion = map['schemaVersion'];
    final schemaVersion = rawVersion is int ? rawVersion : null;

    if (schemaVersion != AppConstants.backupSchemaVersion) {
      return const ResultFailure(
        BackupValidationFailure(
          'Unsupported backup schema version.',
          code: 'backup_unsupported_version',
        ),
      );
    }

    final rawTasks = map['tasks'];
    final rawProjects = map['projects'];
    if (rawTasks is! List || rawProjects is! List) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup must contain tasks and projects lists.',
          code: 'backup_missing_collections',
        ),
      );
    }

    final parsedProjects = <ProjectModel>[];
    final seenProjectIds = <String>{};
    for (final item in rawProjects) {
      if (item is! Map) {
        return const ResultFailure(
          BackupValidationFailure(
            'Backup contains an invalid project entry.',
            code: 'backup_invalid_project',
          ),
        );
      }
      try {
        final invalidReason = _validateProjectJson(
          Map<String, dynamic>.from(item),
        );
        if (invalidReason != null) {
          return ResultFailure(invalidReason);
        }
        final model = ProjectModel.fromJson(Map<String, dynamic>.from(item));
        model.toEntity();
        if (!seenProjectIds.add(model.id)) {
          return const ResultFailure(
            BackupValidationFailure(
              'Backup contains duplicate project IDs.',
              code: 'backup_duplicate_id',
            ),
          );
        }
        parsedProjects.add(model);
      } catch (_) {
        return const ResultFailure(
          BackupValidationFailure(
            'Backup contains a malformed project record.',
            code: 'backup_invalid_project',
          ),
        );
      }
    }

    final parsedTasks = <TaskModel>[];
    final seenTaskIds = <String>{};
    for (final item in rawTasks) {
      if (item is! Map) {
        return const ResultFailure(
          BackupValidationFailure(
            'Backup contains an invalid task entry.',
            code: 'backup_invalid_task',
          ),
        );
      }
      try {
        final invalidReason = _validateTaskJson(
          Map<String, dynamic>.from(item),
        );
        if (invalidReason != null) {
          return ResultFailure(invalidReason);
        }
        final model = TaskModel.fromJson(Map<String, dynamic>.from(item));
        model.toEntity();
        if (!seenTaskIds.add(model.id)) {
          return const ResultFailure(
            BackupValidationFailure(
              'Backup contains duplicate task IDs.',
              code: 'backup_duplicate_id',
            ),
          );
        }
        parsedTasks.add(model);
      } catch (_) {
        return const ResultFailure(
          BackupValidationFailure(
            'Backup contains a malformed task record.',
            code: 'backup_invalid_task',
          ),
        );
      }
    }

    for (final task in parsedTasks) {
      if (task.projectId != null && !seenProjectIds.contains(task.projectId)) {
        return const ResultFailure(
          BackupValidationFailure(
            'Backup task references a project that does not exist.',
            code: 'backup_invalid_relationship',
          ),
        );
      }
    }

    String? displayName;
    bool? hasCompletedOnboarding;
    String? languageCode;
    String? acknowledgedUpcomingSignature;
    int? snoozeDurationMinutes;

    final rawSettings = map['settings'];
    if (rawSettings is! Map) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup settings must be a JSON object.',
          code: 'backup_invalid_settings',
        ),
      );
    }
    final settings = Map<String, dynamic>.from(rawSettings);
    if (!settings.containsKey('displayName') ||
        !settings.containsKey('hasCompletedOnboarding') ||
        !settings.containsKey('languageCode')) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup settings are missing required fields.',
          code: 'backup_invalid_settings',
        ),
      );
    }
    final rawName = settings['displayName'];
    if (rawName != null) {
      if (rawName is! String || rawName.trim().isEmpty) {
        return const ResultFailure(
          BackupValidationFailure(
            'Backup display name is invalid.',
            code: 'backup_invalid_settings',
          ),
        );
      }
      displayName = rawName.trim();
    }
    final rawOnboarding = settings['hasCompletedOnboarding'];
    if (rawOnboarding is! bool) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup onboarding state is invalid.',
          code: 'backup_invalid_settings',
        ),
      );
    }
    hasCompletedOnboarding = rawOnboarding;
    final rawLang = settings['languageCode'];
    if (rawLang != 'en' && rawLang != 'fa') {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup language code is invalid.',
          code: 'backup_invalid_settings',
        ),
      );
    }
    languageCode = rawLang as String;
    final rawSig = settings['acknowledgedUpcomingSignature'];
    if (rawSig != null && rawSig is! String) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup notification signature is invalid.',
          code: 'backup_invalid_settings',
        ),
      );
    }
    acknowledgedUpcomingSignature = rawSig as String?;
    final rawSnoozeDuration = settings['snoozeDurationMinutes'];
    if (rawSnoozeDuration != null) {
      if (rawSnoozeDuration is! int ||
          !{5, 10, 15, 30, 60}.contains(rawSnoozeDuration)) {
        return const ResultFailure(
          BackupValidationFailure(
            'Backup snooze duration is invalid.',
            code: 'backup_invalid_settings',
          ),
        );
      }
      snoozeDurationMinutes = rawSnoozeDuration;
    }

    final exportedAtIso = map['exportedAt'];
    if (exportedAtIso is! String || DateTime.tryParse(exportedAtIso) == null) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup export timestamp is invalid.',
          code: 'backup_invalid_timestamp',
        ),
      );
    }

    return Success(
      _ParsedBackup(
        schemaVersion: schemaVersion!,
        exportedAtIso: exportedAtIso,
        tasks: parsedTasks,
        projects: parsedProjects,
        displayName: displayName,
        hasCompletedOnboarding: hasCompletedOnboarding,
        languageCode: languageCode,
        acknowledgedUpcomingSignature: acknowledgedUpcomingSignature,
        snoozeDurationMinutes: snoozeDurationMinutes,
      ),
    );
  }

  BackupValidationFailure? _validateProjectJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final category = json['category'];
    final dueDate = json['dueDate'];
    final createdAt = json['createdAt'];
    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        category is! String ||
        !ProjectCategory.values.any(
          (value) => value.label.toLowerCase() == category.toLowerCase(),
        ) ||
        (dueDate != null &&
            (dueDate is! String ||
                DateTimeUtils.tryParseLocalDate(dueDate) == null)) ||
        createdAt is! String ||
        DateTimeUtils.tryParseLocalDate(createdAt) == null) {
      return const BackupValidationFailure(
        'Backup contains a malformed project record.',
        code: 'backup_invalid_project',
      );
    }
    return null;
  }

  BackupValidationFailure? _validateTaskJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final projectId = json['projectId'];
    final priority = json['priority'];
    final status = json['status'];
    final dueDate = json['dueDate'];
    final dueTime = json['dueTime'];
    final reminderEnabled = json['reminderEnabled'];
    final reminderOffset = json['reminderOffsetMinutes'];
    final createdAt = json['createdAt'];
    final updatedAt = json['updatedAt'];
    final subtasks = json['subtasks'];

    if (id is! String ||
        id.trim().isEmpty ||
        title is! String ||
        title.trim().isEmpty ||
        description is! String ||
        (projectId != null && projectId is! String) ||
        priority is! String ||
        !TaskPriority.values.any(
          (value) => value.label.toLowerCase() == priority.toLowerCase(),
        ) ||
        status is! String ||
        !TaskStatus.values.any(
          (value) => value.label.toLowerCase() == status.toLowerCase(),
        ) ||
        dueDate is! String ||
        DateTimeUtils.tryParseLocalDate(dueDate) == null ||
        dueTime is! String ||
        DateTimeUtils.tryParseTimeOfDay(dueTime) == null ||
        reminderEnabled is! bool ||
        reminderOffset is! int ||
        !AppConstants.reminderOffsets.contains(reminderOffset) ||
        createdAt is! String ||
        DateTimeUtils.tryParseLocalDate(createdAt) == null ||
        updatedAt is! String ||
        DateTimeUtils.tryParseLocalDate(updatedAt) == null ||
        subtasks is! List) {
      return const BackupValidationFailure(
        'Backup contains a malformed task record.',
        code: 'backup_invalid_task',
      );
    }

    for (final item in subtasks) {
      if (item is! Map) {
        return const BackupValidationFailure(
          'Backup contains a malformed subtask record.',
          code: 'backup_invalid_task',
        );
      }
      final subtask = Map<String, dynamic>.from(item);
      final done = subtask['done'] ?? subtask['isDone'];
      if (subtask['id'] is! String ||
          (subtask['id'] as String).trim().isEmpty ||
          subtask['title'] is! String ||
          (subtask['title'] as String).trim().isEmpty ||
          done is! bool) {
        return const BackupValidationFailure(
          'Backup contains a malformed subtask record.',
          code: 'backup_invalid_task',
        );
      }
    }
    return null;
  }
}
