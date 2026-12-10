import 'dart:async';

import 'package:daymark/app/app.dart';
import 'package:daymark/app/locale/app_locale_cubit.dart';
import 'package:daymark/app/router/app_router.dart';
import 'package:daymark/app/router/route_names.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/features/profile/domain/repositories/profile_repository.dart';
import 'package:daymark/features/profile/domain/usecases/get_user_profile.dart';
import 'package:daymark/features/profile/domain/usecases/save_app_language.dart';
import 'package:daymark/features/reminders/domain/entities/notification_interaction.dart';
import 'package:daymark/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:daymark/features/reminders/domain/usecases/reconcile_reminders.dart';
import 'package:daymark/features/tasks/domain/repositories/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockReminderRepository extends Mock implements ReminderRepository {}

class _MockTaskRepository extends Mock implements TaskRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _MockGetUserProfile extends Mock implements GetUserProfile {}

class _MockSaveAppLanguage extends Mock implements SaveAppLanguage {}

void main() {
  late StreamController<String> tapController;
  late StreamController<NotificationInteraction> interactionController;
  late _MockReminderRepository reminderRepository;
  late AppLocaleCubit localeCubit;
  late ReconcileReminders reconcileReminders;
  late AppRouter appRouter;

  setUp(() {
    tapController = StreamController<String>.broadcast();
    interactionController =
        StreamController<NotificationInteraction>.broadcast();
    reminderRepository = _MockReminderRepository();
    final taskRepository = _MockTaskRepository();
    final profileRepository = _MockProfileRepository();
    localeCubit = AppLocaleCubit(
      getUserProfile: _MockGetUserProfile(),
      saveAppLanguage: _MockSaveAppLanguage(),
      initialLanguageCode: 'en',
    );
    reconcileReminders = ReconcileReminders(
      taskRepository,
      profileRepository,
      reminderRepository,
    );

    when(() => reminderRepository.initialize())
        .thenAnswer((_) async => const Success(null));
    when(() => reminderRepository.notificationTapTaskIds)
        .thenAnswer((_) => tapController.stream);
    when(() => reminderRepository.notificationInteractions)
        .thenAnswer((_) => interactionController.stream);
    when(() => reminderRepository.consumeInitialNotificationTaskId())
        .thenAnswer((_) async => null);
    when(() => reminderRepository.consumeInitialNotificationInteraction())
        .thenAnswer((_) async => null);
    when(
      () => reminderRepository.reconcileAllReminders(
        any(),
        localeCode: any(named: 'localeCode'),
      ),
    ).thenAnswer((_) async => const Success(0));
    when(() => taskRepository.getAllTasks())
        .thenAnswer((_) async => const Success([]));

    final router = GoRouter(
      initialLocation: RoutePaths.today,
      routes: [
        GoRoute(path: RoutePaths.today, builder: (_, _) => const Text('Today')),
        GoRoute(
          path: RoutePaths.taskDetails,
          builder: (_, state) => Text('Task ${state.pathParameters['id']}'),
        ),
      ],
    );
    appRouter = AppRouter.withRouter(router);
  });

  tearDown(() async {
    await tapController.close();
    await interactionController.close();
    await localeCubit.close();
    appRouter.router.dispose();
  });

  testWidgets('warm notification tap opens the matching task', (tester) async {
    await tester.pumpWidget(
      DaymarkApp(
        initialLocation: RoutePaths.today,
        localeCubit: localeCubit,
        reminderRepository: reminderRepository,
        reconcileReminders: reconcileReminders,
        appRouter: appRouter,
      ),
    );
    await tester.pumpAndSettle();

    tapController.add('t_42');
    await tester.pumpAndSettle();

    expect(find.text('Task t_42'), findsOneWidget);
  });

  testWidgets('cold-start notification opens the matching task once', (
    tester,
  ) async {
    when(() => reminderRepository.consumeInitialNotificationTaskId())
        .thenAnswer((_) async => 't_cold');

    await tester.pumpWidget(
      DaymarkApp(
        initialLocation: RoutePaths.today,
        localeCubit: localeCubit,
        reminderRepository: reminderRepository,
        reconcileReminders: reconcileReminders,
        appRouter: appRouter,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Task t_cold'), findsOneWidget);
  });
}
