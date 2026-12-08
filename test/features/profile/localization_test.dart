import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/app/locale/app_locale_cubit.dart';
import 'package:daymark/config/app_build_config.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:daymark/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:daymark/features/profile/domain/usecases/get_user_profile.dart';
import 'package:daymark/features/profile/domain/usecases/save_app_language.dart';
import 'package:daymark/features/tasks/data/datasources/task_local_datasource_impl.dart';
import 'package:daymark/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../tasks/data/task_data_test.dart';
import 'profile_test.dart';

void main() {
  group('Language Resolution Priority', () {
    test('no saved preference + default en -> en', () async {
      final storage = InMemoryLocalStorage();
      final ds = ProfileLocalDataSourceImpl(
        storage,
        buildDefaultLanguageCode: 'en',
      );
      final profile = await ds.getProfile();
      expect(profile.languageCode, 'en');
    });

    test('no saved preference + default fa -> fa', () async {
      final storage = InMemoryLocalStorage();
      final ds = ProfileLocalDataSourceImpl(
        storage,
        buildDefaultLanguageCode: 'fa',
      );
      final profile = await ds.getProfile();
      expect(profile.languageCode, 'fa');
    });

    test('saved en + default fa -> en', () async {
      final storage = InMemoryLocalStorage();
      await storage.writeString(
        StorageKeys.settingsBox,
        StorageKeys.appLanguageCodeKey,
        'en',
      );
      final ds = ProfileLocalDataSourceImpl(
        storage,
        buildDefaultLanguageCode: 'fa',
      );
      final profile = await ds.getProfile();
      expect(profile.languageCode, 'en');
    });

    test('saved fa + default en -> fa', () async {
      final storage = InMemoryLocalStorage();
      await storage.writeString(
        StorageKeys.settingsBox,
        StorageKeys.appLanguageCodeKey,
        'fa',
      );
      final ds = ProfileLocalDataSourceImpl(
        storage,
        buildDefaultLanguageCode: 'en',
      );
      final profile = await ds.getProfile();
      expect(profile.languageCode, 'fa');
    });

    test(
      'invalid saved value falls back safely to build default / en',
      () async {
        final storage = InMemoryLocalStorage();
        await storage.writeString(
          StorageKeys.settingsBox,
          StorageKeys.appLanguageCodeKey,
          'fr',
        );
        final ds = ProfileLocalDataSourceImpl(
          storage,
          buildDefaultLanguageCode: 'fa',
        );
        final profile = await ds.getProfile();
        expect(profile.languageCode, 'fa');
      },
    );

    test('invalid build configuration falls back safely to en', () {
      expect(AppBuildConfig.resolveDefaultLanguageCode('de'), 'en');
      expect(AppBuildConfig.resolveDefaultLanguageCode(''), 'en');
      expect(AppBuildConfig.resolveDefaultLanguageCode('FA'), 'fa');
    });
  });

  group('Language Persistence across Hive close/reopen', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('daymark_locale_hive_');
      Hive.init(tempDir.path);
    });

    tearDown(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'persists language across restart without modifying displayName or tasks',
      () async {
        final storage1 = HiveLocalStorageImpl(skipFlutterInit: true);
        await storage1.init();

        final profileRepo1 = ProfileRepositoryImpl(
          ProfileLocalDataSourceImpl(storage1),
        );
        final taskRepo1 = TaskRepositoryImpl(TaskLocalDataSourceImpl(storage1));

        await profileRepo1.saveDisplayName('Ramtin');
        await taskRepo1.createTask(
          TaskEntity(
            id: 't1',
            title: 'Keep intact',
            description: '',
            projectId: null,
            priority: TaskPriority.medium,
            status: TaskStatus.active,
            dueDate: DateTime(2026, 12, 8),
            dueTime: '10:00 AM',
            reminderEnabled: false,
            reminderOffsetMinutes: 30,
            createdAt: DateTime(2026, 12, 8),
            updatedAt: DateTime(2026, 12, 8),
            subtasks: const [],
          ),
        );

        await profileRepo1.saveLanguageCode('fa');
        await Hive.close();

        Hive.init(tempDir.path);
        final storage2 = HiveLocalStorageImpl(skipFlutterInit: true);
        await storage2.init();

        final profileRepo2 = ProfileRepositoryImpl(
          ProfileLocalDataSourceImpl(storage2),
        );
        final taskRepo2 = TaskRepositoryImpl(TaskLocalDataSourceImpl(storage2));

        final restoredProfile = (await profileRepo2.getProfile()).valueOrNull!;
        expect(restoredProfile.languageCode, 'fa');
        expect(restoredProfile.displayName, 'Ramtin');

        final restoredTasks = (await taskRepo2.getAllTasks()).valueOrNull!;
        expect(restoredTasks.length, 1);
        expect(restoredTasks.single.title, 'Keep intact');
      },
    );
  });

  group('AppLocaleCubit', () {
    late FakeProfileRepository repo;

    setUp(() {
      repo = FakeProfileRepository();
    });

    blocTest<AppLocaleCubit, AppLocaleState>(
      'changes locale from en to fa and back to en',
      build: () => AppLocaleCubit(
        getUserProfile: GetUserProfile(repo),
        saveAppLanguage: SaveAppLanguage(repo),
        initialLanguageCode: 'en',
      ),
      act: (cubit) async {
        await cubit.changeLanguage('fa');
        await cubit.changeLanguage('en');
      },
      expect: () => [
        const AppLocaleState(locale: Locale('fa')),
        const AppLocaleState(locale: Locale('en')),
      ],
    );
  });
}
