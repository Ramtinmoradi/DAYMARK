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
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../../../tasks/data/models/task_model.dart';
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
  });

  final int schemaVersion;
  final String exportedAtIso;
  final List<TaskModel> tasks;
  final List<ProjectModel> projects;
  final String? displayName;
  final bool? hasCompletedOnboarding;
  final String? languageCode;
  final String? acknowledgedUpcomingSignature;
}

class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl({
    required LocalStorage storage,
    required ReminderRepository reminderRepository,
    DateTime Function()? nowProvider,
  }) : _storage = storage,
       _reminderRepository = reminderRepository,
       _nowProvider = nowProvider ?? DateTime.now;

  final LocalStorage _storage;
  final ReminderRepository _reminderRepository;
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

    // Snapshot existing boxes before mutating so any write error rolls back.
    List<Map<String, dynamic>> previousTasks = const [];
    List<Map<String, dynamic>> previousProjects = const [];
    String? prevDisplayName;
    bool? prevOnboarding;
    String? prevLanguage;
    String? prevUpcomingSig;

    try {
      previousTasks = await _storage.readAllRecords(StorageKeys.tasksBox);
      previousProjects = await _storage.readAllRecords(StorageKeys.projectsBox);
      prevDisplayName = await _storage.readString(
        StorageKeys.settingsBox,
        StorageKeys.displayNameKey,
      );
      prevOnboarding = await _storage.readBool(
        StorageKeys.settingsBox,
        StorageKeys.profileOnboardingCompletedKey,
      );
      prevLanguage = await _storage.readString(
        StorageKeys.settingsBox,
        StorageKeys.appLanguageCodeKey,
      );
      prevUpcomingSig = await _storage.readString(
        StorageKeys.settingsBox,
        StorageKeys.acknowledgedUpcomingSignatureKey,
      );
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }

    try {
      await _storage.clearBox(StorageKeys.tasksBox);
      await _storage.clearBox(StorageKeys.projectsBox);
      await _storage.clearBox(StorageKeys.settingsBox);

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

      final taskEntities = data.tasks.map((m) => m.toEntity()).toList();
      final reconcileResult = await _reminderRepository.reconcileAllReminders(
        taskEntities,
        localeCode: resolvedLanguage,
      );

      return Success(
        BackupImportSummary(
          taskCount: data.tasks.length,
          projectCount: data.projects.length,
          reconciledReminderCount: reconcileResult.valueOrNull ?? 0,
          languageCode: resolvedLanguage,
          displayName: data.displayName,
        ),
      );
    } catch (e) {
      // Best-effort rollback on failure
      try {
        await _storage.clearBox(StorageKeys.tasksBox);
        await _storage.clearBox(StorageKeys.projectsBox);
        await _storage.clearBox(StorageKeys.settingsBox);
        if (previousTasks.isNotEmpty) {
          await _storage.writeAllRecords(StorageKeys.tasksBox, {
            for (final t in previousTasks)
              if (t['id'] != null) t['id'].toString(): t,
          });
        }
        if (previousProjects.isNotEmpty) {
          await _storage.writeAllRecords(StorageKeys.projectsBox, {
            for (final p in previousProjects)
              if (p['id'] != null) p['id'].toString(): p,
          });
        }
        if (prevDisplayName != null) {
          await _storage.writeString(
            StorageKeys.settingsBox,
            StorageKeys.displayNameKey,
            prevDisplayName,
          );
        }
        if (prevOnboarding != null) {
          await _storage.writeBool(
            StorageKeys.settingsBox,
            StorageKeys.profileOnboardingCompletedKey,
            prevOnboarding,
          );
        }
        if (prevLanguage != null) {
          await _storage.writeString(
            StorageKeys.settingsBox,
            StorageKeys.appLanguageCodeKey,
            prevLanguage,
          );
        }
        if (prevUpcomingSig != null) {
          await _storage.writeString(
            StorageKeys.settingsBox,
            StorageKeys.acknowledgedUpcomingSignatureKey,
            prevUpcomingSig,
          );
        }
      } catch (_) {}

      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  Result<_ParsedBackup> _parseAndValidate(String rawJson) {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      return const ResultFailure(
        BackupValidationFailure(
          'Backup JSON is empty.',
          code: 'backup_empty',
        ),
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
    final rawVersion = map['schemaVersion'];
    final schemaVersion = rawVersion is int
        ? rawVersion
        : (rawVersion is num ? rawVersion.toInt() : null);

    if (schemaVersion == null ||
        schemaVersion < 1 ||
        schemaVersion > AppConstants.backupSchemaVersion) {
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

    String? displayName;
    bool? hasCompletedOnboarding;
    String? languageCode;
    String? acknowledgedUpcomingSignature;

    final rawSettings = map['settings'];
    if (rawSettings != null) {
      if (rawSettings is! Map) {
        return const ResultFailure(
          BackupValidationFailure(
            'Backup settings must be a JSON object.',
            code: 'backup_invalid_settings',
          ),
        );
      }
      final settings = Map<String, dynamic>.from(rawSettings);
      final rawName = settings['displayName'];
      if (rawName != null) {
        displayName = rawName.toString();
      }
      final rawOnboarding = settings['hasCompletedOnboarding'];
      if (rawOnboarding is bool) {
        hasCompletedOnboarding = rawOnboarding;
      }
      final rawLang = settings['languageCode']?.toString();
      if (rawLang != null && (rawLang == 'en' || rawLang == 'fa')) {
        languageCode = rawLang;
      }
      final rawSig = settings['acknowledgedUpcomingSignature'];
      if (rawSig != null) {
        acknowledgedUpcomingSignature = rawSig.toString();
      }
    }

    final exportedAtIso =
        map['exportedAt']?.toString() ??
        DateTimeUtils.toIsoDate(DateTimeUtils.today());

    return Success(
      _ParsedBackup(
        schemaVersion: schemaVersion,
        exportedAtIso: exportedAtIso,
        tasks: parsedTasks,
        projects: parsedProjects,
        displayName: displayName,
        hasCompletedOnboarding: hasCompletedOnboarding,
        languageCode: languageCode,
        acknowledgedUpcomingSignature: acknowledgedUpcomingSignature,
      ),
    );
  }
}
