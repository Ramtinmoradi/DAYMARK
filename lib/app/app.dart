import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_build_config.dart';
import '../core/constants/app_constants.dart';
import '../core/design_system/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'di/injection.dart';
import 'locale/app_locale_cubit.dart';
import 'router/app_router.dart';
import 'router/route_names.dart';

class DaymarkApp extends StatefulWidget {
  const DaymarkApp({
    this.initialLocation = RoutePaths.today,
    this.initialLanguageCode,
    this.localeCubit,
    super.key,
  });

  final String initialLocation;
  final String? initialLanguageCode;
  final AppLocaleCubit? localeCubit;

  @override
  State<DaymarkApp> createState() => _DaymarkAppState();
}

class _DaymarkAppState extends State<DaymarkApp> {
  late final AppRouter _appRouter;
  late final AppLocaleCubit _localeCubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(initialLocation: widget.initialLocation);
    if (widget.localeCubit != null) {
      _localeCubit = widget.localeCubit!;
      _ownsCubit = false;
    } else {
      _localeCubit = getIt<AppLocaleCubit>(
        param1:
            widget.initialLanguageCode ??
            AppBuildConfig.resolveDefaultLanguageCode(),
      );
      _ownsCubit = true;
    }
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _localeCubit.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppLocaleCubit>.value(
      value: _localeCubit,
      child: BlocBuilder<AppLocaleCubit, AppLocaleState>(
        builder: (context, localeState) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            locale: localeState.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: _appRouter.router,
          );
        },
      ),
    );
  }
}
