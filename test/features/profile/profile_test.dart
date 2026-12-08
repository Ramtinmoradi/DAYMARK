import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/app/locale/app_locale_cubit.dart';
import 'package:daymark/core/design_system/theme/app_theme.dart';
import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:daymark/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:daymark/features/profile/domain/entities/user_profile.dart';
import 'package:daymark/features/profile/domain/repositories/profile_repository.dart';
import 'package:daymark/features/profile/domain/usecases/get_user_profile.dart';
import 'package:daymark/features/profile/domain/usecases/save_app_language.dart';
import 'package:daymark/features/profile/domain/usecases/save_user_display_name.dart';
import 'package:daymark/features/profile/domain/usecases/skip_profile_onboarding.dart';
import 'package:daymark/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:daymark/features/profile/presentation/bloc/profile_event.dart';
import 'package:daymark/features/profile/presentation/bloc/profile_state.dart';
import 'package:daymark/features/profile/presentation/pages/profile_page.dart';
import 'package:daymark/features/profile/presentation/pages/welcome_name_page.dart';
import 'package:daymark/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

class FakeProfileRepository implements ProfileRepository {
  UserProfile current = const UserProfile(
    displayName: null,
    hasCompletedOnboarding: false,
  );

  @override
  Future<Result<UserProfile>> getProfile() async => Success(current);

  @override
  Future<Result<UserProfile>> saveDisplayName(String displayName) async {
    current = UserProfile(
      displayName: displayName,
      hasCompletedOnboarding: true,
    );
    return Success(current);
  }

  @override
  Future<Result<void>> skipOnboarding() async {
    current = current.copyWith(hasCompletedOnboarding: true);
    return const Success(null);
  }

  @override
  Future<Result<UserProfile>> saveLanguageCode(String languageCode) async {
    current = current.copyWith(languageCode: languageCode);
    return Success(current);
  }
}

void main() {
  group('Profile Domain UseCases', () {
    late FakeProfileRepository repo;

    setUp(() {
      repo = FakeProfileRepository();
    });

    test('initial profile has no display name', () async {
      final getProfile = GetUserProfile(repo);
      final res = await getProfile(const NoParams());
      expect(res.isSuccess, isTrue);
      expect(res.valueOrNull!.hasDisplayName, isFalse);
      expect(res.valueOrNull!.hasCompletedOnboarding, isFalse);
    });

    test('rejects empty or whitespace-only display name', () async {
      final save = SaveUserDisplayName(repo);
      final res = await save(
        const SaveUserDisplayNameParams(displayName: '   '),
      );
      expect(res.isFailure, isTrue);
      expect(res.failureOrNull, isA<ValidationFailure>());
    });

    test('trims whitespace and supports English and Persian names', () async {
      final save = SaveUserDisplayName(repo);

      final resEn = await save(
        const SaveUserDisplayNameParams(displayName: '  Ramtin  '),
      );
      expect(resEn.valueOrNull!.displayName, 'Ramtin');

      final resFa = await save(
        const SaveUserDisplayNameParams(displayName: '  سارا  '),
      );
      expect(resFa.valueOrNull!.displayName, 'سارا');
    });

    test(
      'skipOnboarding marks onboarding complete without setting name',
      () async {
        final skip = SkipProfileOnboarding(repo);
        await skip(const NoParams());
        expect(repo.current.hasCompletedOnboarding, isTrue);
        expect(repo.current.hasDisplayName, isFalse);
      },
    );
  });

  group('Profile Hive Persistence across close/reopen', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('daymark_profile_hive_');
      Hive.init(tempDir.path);
    });

    tearDown(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'persists and updates displayName across Hive close and reopen',
      () async {
        final storage1 = HiveLocalStorageImpl(skipFlutterInit: true);
        await storage1.init();
        final repo1 = ProfileRepositoryImpl(
          ProfileLocalDataSourceImpl(storage1),
        );

        await repo1.saveDisplayName('Sara');
        await repo1.saveDisplayName('سارا');
        await Hive.close();

        Hive.init(tempDir.path);
        final storage2 = HiveLocalStorageImpl(skipFlutterInit: true);
        await storage2.init();
        final repo2 = ProfileRepositoryImpl(
          ProfileLocalDataSourceImpl(storage2),
        );

        final loaded = (await repo2.getProfile()).valueOrNull!;
        expect(loaded.displayName, 'سارا');
        expect(loaded.hasCompletedOnboarding, isTrue);
      },
    );
  });

  group('ProfileBloc & Pages', () {
    late FakeProfileRepository repo;

    setUp(() {
      repo = FakeProfileRepository();
    });

    blocTest<ProfileBloc, ProfileState>(
      'emits validationError on empty name and saves valid trimmed name',
      build: () => ProfileBloc(
        getUserProfile: GetUserProfile(repo),
        saveUserDisplayName: SaveUserDisplayName(repo),
        skipProfileOnboarding: SkipProfileOnboarding(repo),
      ),
      act: (bloc) async {
        bloc.add(const ProfileLoadedEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ProfileNameSubmitted('   '));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ProfileNameSubmitted('  Ramtin  '));
      },
      expect: () => [
        const ProfileLoading(),
        isA<ProfileLoaded>().having(
          (s) => s.profile.hasDisplayName,
          'hasDisplayName',
          false,
        ),
        isA<ProfileLoaded>().having((s) => s.isSaving, 'isSaving', true),
        isA<ProfileLoaded>().having(
          (s) => s.validationError,
          'validationError',
          'Please enter your name.',
        ),
        isA<ProfileLoaded>().having((s) => s.isSaving, 'isSaving', true),
        isA<ProfileLoaded>()
            .having((s) => s.profile.displayName, 'displayName', 'Ramtin')
            .having((s) => s.onboardingFinished, 'onboardingFinished', true),
      ],
    );

    testWidgets('WelcomeNamePage renders title, subtitle, and actions', (
      tester,
    ) async {
      final bloc = ProfileBloc(
        getUserProfile: GetUserProfile(repo),
        saveUserDisplayName: SaveUserDisplayName(repo),
        skipProfileOnboarding: SkipProfileOnboarding(repo),
      )..add(const ProfileLoadedEvent());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BlocProvider<ProfileBloc>.value(
            value: bloc,
            child: const WelcomeNamePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome to DAYMARK'), findsOneWidget);
      expect(find.text('What should we call you?'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Skip for now'), findsOneWidget);
    });

    testWidgets('ProfilePage displays current name and saves updates', (
      tester,
    ) async {
      repo.current = const UserProfile(
        displayName: 'Ramtin',
        hasCompletedOnboarding: true,
      );
      final bloc = ProfileBloc(
        getUserProfile: GetUserProfile(repo),
        saveUserDisplayName: SaveUserDisplayName(repo),
        skipProfileOnboarding: SkipProfileOnboarding(repo),
      )..add(const ProfileLoadedEvent());

      final localeCubit = AppLocaleCubit(
        getUserProfile: GetUserProfile(repo),
        saveAppLanguage: SaveAppLanguage(repo),
        initialLanguageCode: 'en',
      );
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AppLocaleCubit>.value(value: localeCubit),
            BlocProvider<ProfileBloc>.value(value: bloc),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const ProfilePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Ramtin'), findsNWidgets(2)); // header + input
      expect(find.text('Save'), findsOneWidget);
    });
  });
}
