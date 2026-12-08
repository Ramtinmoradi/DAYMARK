import 'package:daymark/app/locale/app_locale_cubit.dart';
import 'package:daymark/core/design_system/theme/app_theme.dart';
import 'package:daymark/features/profile/domain/entities/user_profile.dart';
import 'package:daymark/features/profile/domain/usecases/get_user_profile.dart';
import 'package:daymark/features/profile/domain/usecases/save_app_language.dart';
import 'package:daymark/features/profile/domain/usecases/save_user_display_name.dart';
import 'package:daymark/features/profile/domain/usecases/skip_profile_onboarding.dart';
import 'package:daymark/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:daymark/features/profile/presentation/bloc/profile_event.dart';
import 'package:daymark/features/profile/presentation/pages/profile_page.dart';
import 'package:daymark/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_test.dart';

void main() {
  testWidgets(
    'Switches between English (LTR) and Persian (RTL) at runtime without restart',
    (tester) async {
      final repo = FakeProfileRepository()
        ..current = const UserProfile(
          displayName: 'Ramtin',
          hasCompletedOnboarding: true,
          languageCode: 'en',
        );

      final localeCubit = AppLocaleCubit(
        getUserProfile: GetUserProfile(repo),
        saveAppLanguage: SaveAppLanguage(repo),
        initialLanguageCode: 'en',
      );
      final profileBloc = ProfileBloc(
        getUserProfile: GetUserProfile(repo),
        saveUserDisplayName: SaveUserDisplayName(repo),
        skipProfileOnboarding: SkipProfileOnboarding(repo),
      )..add(const ProfileLoadedEvent());

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AppLocaleCubit>.value(value: localeCubit),
            BlocProvider<ProfileBloc>.value(value: profileBloc),
          ],
          child: BlocBuilder<AppLocaleCubit, AppLocaleState>(
            builder: (context, state) {
              return MaterialApp(
                theme: AppTheme.lightTheme,
                locale: state.locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: const ProfilePage(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify English (LTR)
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(ProfilePage))),
        TextDirection.ltr,
      );

      // Tap فارسی to switch to Persian (RTL) immediately
      await tester.tap(find.text('فارسی'));
      await tester.pumpAndSettle();

      expect(find.text('پروفایل'), findsOneWidget);
      expect(find.text('زبان'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(ProfilePage))),
        TextDirection.rtl,
      );

      // Tap English to switch back to English (LTR)
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(ProfilePage))),
        TextDirection.ltr,
      );
    },
  );
}
