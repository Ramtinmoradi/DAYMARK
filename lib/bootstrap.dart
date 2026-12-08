import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/di/injection.dart';
import 'app/router/route_names.dart';
import 'config/app_build_config.dart';
import 'core/design_system/theme/app_colors.dart';
import 'core/design_system/theme/app_theme.dart';
import 'core/design_system/tokens/app_spacing.dart';
import 'core/design_system/widgets/common/app_empty_state.dart';
import 'core/usecase/usecase.dart';
import 'features/profile/domain/usecases/get_user_profile.dart';
import 'l10n/app_localizations.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await configureDependencies();
    final profileResult = await getIt<GetUserProfile>()(const NoParams());
    final initialRoute = profileResult.fold(
      onFailure: (_) => RoutePaths.today,
      onSuccess: (profile) =>
          (!profile.hasCompletedOnboarding && !profile.hasDisplayName)
          ? RoutePaths.welcome
          : RoutePaths.today,
    );
    final initialLanguageCode = profileResult.fold(
      onFailure: (_) => AppBuildConfig.resolveDefaultLanguageCode(),
      onSuccess: (profile) => profile.languageCode,
    );
    runApp(
      DaymarkApp(
        initialLocation: initialRoute,
        initialLanguageCode: initialLanguageCode,
      ),
    );
  } catch (e) {
    runApp(_StorageStartupFailureApp(errorMessage: e.toString()));
  }
}

class _StorageStartupFailureApp extends StatelessWidget {
  const _StorageStartupFailureApp({required this.errorMessage});

  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    final defaultLocale = Locale(AppBuildConfig.resolveDefaultLanguageCode());
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: defaultLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (ctx) {
          final l10n = AppLocalizations.of(ctx)!;
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AppEmptyState(
                  icon: Icons.storage_rounded,
                  title: l10n.storageUnavailableTitle,
                  message: l10n.storageUnavailableMessage(errorMessage),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
