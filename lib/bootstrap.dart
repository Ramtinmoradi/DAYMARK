import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/injection.dart';
import 'app/router/route_names.dart';
import 'config/app_build_config.dart';
import 'core/constants/app_assets.dart';
import 'core/design_system/theme/app_colors.dart';
import 'core/design_system/theme/app_theme.dart';
import 'core/design_system/tokens/app_spacing.dart';
import 'core/design_system/widgets/common/app_empty_state.dart';
import 'core/usecase/usecase.dart';
import 'features/profile/domain/usecases/get_user_profile.dart';
import 'l10n/app_localizations.dart';

Future<void> bootstrap() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  runApp(const _DaymarkBootstrapSplash());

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
  } finally {
    FlutterNativeSplash.remove();
  }
}

class _DaymarkBootstrapSplash extends StatelessWidget {
  const _DaymarkBootstrapSplash();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      color: AppColors.brandWhite,
      home: Scaffold(
        backgroundColor: AppColors.brandWhite,
        body: Center(
          child: Image(
            image: AssetImage(AppAssets.primaryLogo),
            width: 240,
            height: 240,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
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
