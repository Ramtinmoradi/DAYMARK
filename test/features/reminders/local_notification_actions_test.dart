import 'package:daymark/features/reminders/data/datasources/local_notification_datasource.dart';
import 'package:daymark/features/reminders/domain/entities/notification_interaction.dart';
import 'package:daymark/features/reminders/domain/entities/reminder_notification_action.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _MockFlutterLocalNotificationsPlugin extends Mock
    implements FlutterLocalNotificationsPlugin {
  NotificationAppLaunchDetails? launchDetails;

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() => null;

  @override
  Future<NotificationAppLaunchDetails?> getNotificationAppLaunchDetails() =>
      Future.value(launchDetails);
}

void main() {
  late _MockFlutterLocalNotificationsPlugin plugin;

  setUpAll(() {
    tz_data.initializeTimeZones();
    registerFallbackValue(tz.TZDateTime(tz.UTC, 2026));
    registerFallbackValue(const NotificationDetails());
    registerFallbackValue(const InitializationSettings());
    registerFallbackValue(AndroidScheduleMode.inexactAllowWhileIdle);
  });

  setUp(() {
    plugin = _MockFlutterLocalNotificationsPlugin();
    when(
      () => plugin.zonedSchedule(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        scheduledDate: any(named: 'scheduledDate'),
        notificationDetails: any(named: 'notificationDetails'),
        androidScheduleMode: any(named: 'androidScheduleMode'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async {});
  });

  test('schedules v2 channel with sound, vibration, and UI actions', () async {
    DidReceiveNotificationResponseCallback? callback;
    when(
      () => plugin.initialize(
        settings: any(named: 'settings'),
        onDidReceiveNotificationResponse: any(
          named: 'onDidReceiveNotificationResponse',
        ),
      ),
    ).thenAnswer((invocation) async {
      callback =
          invocation.namedArguments[#onDidReceiveNotificationResponse]
              as DidReceiveNotificationResponseCallback?;
      return true;
    });

    final dataSource = LocalNotificationDataSourceImpl(
      plugin: plugin,
      timezoneProvider: () async => TimezoneInfo(identifier: 'Etc/UTC'),
    );
    await dataSource.initialize();
    await dataSource.scheduleNotification(
      id: 1000,
      title: 'Task',
      body: 'Due soon',
      scheduledLocalDateTime: DateTime(2026, 12, 10, 10),
      channelName: 'Task Reminders',
      channelDescription: 'Scheduled reminders',
      payload: 't_1',
      actions: const [
        ReminderNotificationAction(id: 'task_done', title: 'Done'),
        ReminderNotificationAction(id: 'task_snooze', title: 'Remind me later'),
      ],
    );

    final details =
        verify(
              () => plugin.zonedSchedule(
                id: 1000,
                title: any(named: 'title'),
                body: any(named: 'body'),
                scheduledDate: any(named: 'scheduledDate'),
                notificationDetails: captureAny(named: 'notificationDetails'),
                androidScheduleMode: any(named: 'androidScheduleMode'),
                payload: 't_1',
              ),
            ).captured.single
            as NotificationDetails;
    final android = details.android!;
    expect(android.channelId, 'daymark_task_reminders_v2');
    expect(android.importance, Importance.high);
    expect(android.priority, Priority.high);
    expect(android.playSound, isTrue);
    expect(android.enableVibration, isTrue);
    expect(android.vibrationPattern, [0, 250, 150, 250]);
    expect(android.actions!.map((action) => action.id), [
      'task_done',
      'task_snooze',
    ]);
    expect(
      android.actions!.every((action) => action.showsUserInterface),
      isTrue,
    );

    final interactionFuture = dataSource.notificationInteractions.first;
    callback!(
      const NotificationResponse(
        id: 1000,
        actionId: 'task_done',
        payload: 't_1',
        notificationResponseType:
            NotificationResponseType.selectedNotificationAction,
      ),
    );
    expect(
      await interactionFuture,
      const NotificationInteraction(
        notificationId: 1000,
        taskId: 't_1',
        type: NotificationInteractionType.done,
      ),
    );
  });

  test('cold-start interaction is preserved until initialized', () async {
    when(
      () => plugin.initialize(
        settings: any(named: 'settings'),
        onDidReceiveNotificationResponse: any(
          named: 'onDidReceiveNotificationResponse',
        ),
      ),
    ).thenAnswer((_) async => true);
    plugin.launchDetails = const NotificationAppLaunchDetails(
      true,
      notificationResponse: NotificationResponse(
        id: 1000,
        actionId: 'task_snooze',
        payload: 't_1',
        notificationResponseType:
            NotificationResponseType.selectedNotificationAction,
      ),
    );

    final dataSource = LocalNotificationDataSourceImpl(
      plugin: plugin,
      timezoneProvider: () async => TimezoneInfo(identifier: 'Etc/UTC'),
    );
    await dataSource.initialize();

    expect(
      await dataSource.consumeInitialInteraction(),
      const NotificationInteraction(
        notificationId: 1000,
        taskId: 't_1',
        type: NotificationInteractionType.snooze,
      ),
    );
    expect(await dataSource.consumeInitialInteraction(), isNull);
  });
}
