import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/injection.dart';
import 'app/router/route_names.dart';
import 'app/splash/daymark_splash_screen.dart';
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
  runApp(DaymarkBootstrapApp(startup: _initializeApplication()));
}

Future<BootstrapOutcome> _initializeApplication() async {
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
    return BootstrapReady(
      initialLocation: initialRoute,
      initialLanguageCode: initialLanguageCode,
    );
  } catch (e) {
    return BootstrapFailed(errorMessage: e.toString());
  }
}

sealed class BootstrapOutcome {
  const BootstrapOutcome();
}

final class BootstrapReady extends BootstrapOutcome {
  const BootstrapReady({
    required this.initialLocation,
    required this.initialLanguageCode,
  });

  final String initialLocation;
  final String initialLanguageCode;
}

final class BootstrapFailed extends BootstrapOutcome {
  const BootstrapFailed({required this.errorMessage});

  final String errorMessage;
}

class DaymarkBootstrapApp extends StatefulWidget {
  const DaymarkBootstrapApp({
    required this.startup,
    this.readyBuilder,
    super.key,
  });

  final Future<BootstrapOutcome> startup;
  final Widget Function(BootstrapReady)? readyBuilder;

  @override
  State<DaymarkBootstrapApp> createState() => _DaymarkBootstrapAppState();
}

class _DaymarkBootstrapAppState extends State<DaymarkBootstrapApp> {
  BootstrapOutcome? _outcome;
  bool _animationComplete = false;

  @override
  void initState() {
    super.initState();
    widget.startup.then(
      (outcome) {
        if (mounted) {
          setState(() => _outcome = outcome);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (mounted) {
          setState(
            () => _outcome = BootstrapFailed(errorMessage: error.toString()),
          );
        }
      },
    );
  }

  void _handleAnimationComplete() {
    if (_animationComplete) return;
    setState(() => _animationComplete = true);
  }

  @override
  Widget build(BuildContext context) {
    final outcome = _outcome;
    if (outcome == null || !_animationComplete) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        color: AppColors.brandWhite,
        home: DaymarkSplashScreen(
          onAnimationComplete: _handleAnimationComplete,
        ),
      );
    }

    if (outcome is BootstrapFailed) {
      return _StorageStartupFailureApp(errorMessage: outcome.errorMessage);
    }

    final ready = outcome as BootstrapReady;
    return widget.readyBuilder?.call(ready) ??
        DaymarkApp(
          initialLocation: ready.initialLocation,
          initialLanguageCode: ready.initialLanguageCode,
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
