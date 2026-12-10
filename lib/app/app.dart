import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_build_config.dart';
import '../core/constants/app_constants.dart';
import '../core/design_system/theme/app_theme.dart';
import '../features/reminders/domain/entities/notification_interaction.dart';
import '../features/reminders/domain/repositories/reminder_repository.dart';
import '../features/reminders/domain/usecases/reconcile_reminders.dart';
import '../l10n/app_localizations.dart';
import '../shared/extensions/context_extensions.dart';
import 'di/injection.dart';
import 'locale/app_locale_cubit.dart';
import 'router/app_router.dart';
import 'router/route_names.dart';
import 'services/notification_action_handler.dart';

class DaymarkApp extends StatefulWidget {
  const DaymarkApp({
    this.initialLocation = RoutePaths.today,
    this.initialLanguageCode,
    this.localeCubit,
    this.reminderRepository,
    this.reconcileReminders,
    this.notificationActionHandler,
    this.appRouter,
    super.key,
  });

  final String initialLocation;
  final String? initialLanguageCode;
  final AppLocaleCubit? localeCubit;
  final ReminderRepository? reminderRepository;
  final ReconcileReminders? reconcileReminders;
  final NotificationActionHandler? notificationActionHandler;
  final AppRouter? appRouter;

  @override
  State<DaymarkApp> createState() => _DaymarkAppState();
}

class _DaymarkAppState extends State<DaymarkApp> with WidgetsBindingObserver {
  late final AppRouter _appRouter;
  late final AppLocaleCubit _localeCubit;
  late final bool _ownsCubit;
  ReminderRepository? _reminderRepository;
  ReconcileReminders? _reconcileReminders;
  StreamSubscription<String>? _tapSubscription;
  StreamSubscription<NotificationInteraction>? _interactionSubscription;
  NotificationActionHandler? _notificationActionHandler;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appRouter =
        widget.appRouter ?? AppRouter(initialLocation: widget.initialLocation);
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

    _reminderRepository =
        widget.reminderRepository ??
        (getIt.isRegistered<ReminderRepository>()
            ? getIt<ReminderRepository>()
            : null);
    _reconcileReminders =
        widget.reconcileReminders ??
        (getIt.isRegistered<ReconcileReminders>()
            ? getIt<ReconcileReminders>()
            : null);

    _notificationActionHandler =
        widget.notificationActionHandler ??
        (getIt.isRegistered<NotificationActionHandler>()
            ? getIt<NotificationActionHandler>()
            : null);

    _tapSubscription = _reminderRepository?.notificationTapTaskIds.listen(
      _openTaskFromNotification,
    );
    _interactionSubscription = _reminderRepository?.notificationInteractions
        .listen(_handleNotificationInteraction);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAndReconcileOnStartup();
    });
  }

  Future<void> _initializeAndReconcileOnStartup() async {
    if (!mounted) return;
    final initializeResult = await _reminderRepository?.initialize();
    if (initializeResult?.isFailure ?? false) {
      _showReminderError();
    }
    String? initialTaskId;
    try {
      initialTaskId = await _reminderRepository
          ?.consumeInitialNotificationTaskId();
    } catch (_) {
      _showReminderError();
    }
    if (initialTaskId != null && initialTaskId.isNotEmpty && mounted) {
      _openTaskFromNotification(initialTaskId);
    }
    final initialInteraction = await _reminderRepository
        ?.consumeInitialNotificationInteraction();
    if (initialInteraction != null && mounted) {
      await _handleNotificationInteraction(initialInteraction);
    }
    await _reconcileActiveReminders();
  }

  Future<void> _handleNotificationInteraction(
    NotificationInteraction interaction,
  ) async {
    if (interaction.type == NotificationInteractionType.tap) return;
    final handler = _notificationActionHandler;
    if (handler == null) {
      _showReminderError();
      return;
    }
    final result = await handler.handle(
      interaction,
      localeCode: _localeCubit.state.languageCode,
    );
    if (result.isFailure) {
      _showNotificationActionError();
    }
  }

  void _showNotificationActionError() {
    if (!mounted) return;
    final context =
        _appRouter.router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.notificationActionError)),
    );
  }

  Future<void> _reconcileActiveReminders() async {
    if (_reconcileReminders == null) return;
    final result = await _reconcileReminders!(
      ReconcileRemindersParams(localeCode: _localeCubit.state.languageCode),
    );
    if (result.isFailure) {
      _showReminderError();
    }
  }

  void _showReminderError() {
    if (!mounted) return;
    final context =
        _appRouter.router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.reminderSyncError)));
  }

  void _openTaskFromNotification(String taskId) {
    if (!mounted || taskId.trim().isEmpty) return;
    _appRouter.router.push(
      RoutePaths.taskDetailsLocation(taskId.trim(), returnTo: RoutePaths.today),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reconcileActiveReminders();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tapSubscription?.cancel();
    _interactionSubscription?.cancel();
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
