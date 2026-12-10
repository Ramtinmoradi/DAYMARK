import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/reminder_permission_status.dart';

abstract interface class LocalNotificationDataSource {
  bool get isIOSPlatform;

  Future<void> initialize();

  Future<void> refreshLocalTimezone();

  Future<ReminderPermissionInfo> getPermissionStatus();

  Future<ReminderPermissionInfo> requestPermissions();

  Future<bool> openNotificationSettings();

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledLocalDateTime,
    required String channelName,
    required String channelDescription,
    required String payload,
  });

  Future<void> cancelNotification(int id);

  Future<List<int>> getPendingNotificationIds();

  Stream<String> get notificationTapPayloads;

  Future<String?> consumeInitialPayload();
}

class LocalNotificationDataSourceImpl implements LocalNotificationDataSource {
  LocalNotificationDataSourceImpl({
    FlutterLocalNotificationsPlugin? plugin,
    Future<TimezoneInfo> Function()? timezoneProvider,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _timezoneProvider = timezoneProvider ?? FlutterTimezone.getLocalTimezone;

  static const String channelId = 'daymark_task_reminders';
  static const MethodChannel _permissionChannel = MethodChannel(
    'com.ramtinmoradiii.daymark/notifications',
  );

  final FlutterLocalNotificationsPlugin _plugin;
  final Future<TimezoneInfo> Function() _timezoneProvider;
  final StreamController<String> _tapController =
      StreamController<String>.broadcast();

  bool _initialized = false;
  bool _timeZonesLoaded = false;
  String? _initialLaunchPayload;
  bool _initialPayloadConsumed = false;

  @override
  bool get isIOSPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  bool get _isAndroidPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<String> get notificationTapPayloads => _tapController.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    await refreshLocalTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _handleNotificationResponse,
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      final payload = launchDetails?.notificationResponse?.payload;
      if (payload != null && payload.isNotEmpty) {
        _initialLaunchPayload = payload;
      }
    }

    _initialized = true;
  }

  void _handleNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      _tapController.add(payload);
    }
  }

  @override
  Future<String?> consumeInitialPayload() async {
    if (_initialPayloadConsumed) return null;
    _initialPayloadConsumed = true;
    return _initialLaunchPayload;
  }

  @override
  Future<void> refreshLocalTimezone() async {
    if (!_timeZonesLoaded) {
      tz_data.initializeTimeZones();
      _timeZonesLoaded = true;
    }

    final timezoneInfo = await _timezoneProvider();
    final identifier = timezoneInfo.identifier.trim();
    if (identifier.isEmpty) {
      throw StateError('Device returned an empty IANA timezone identifier.');
    }

    final location = tz.getLocation(identifier);
    tz.setLocalLocation(location);
  }

  @override
  Future<ReminderPermissionInfo> getPermissionStatus() async {
    if (kIsWeb) {
      return const ReminderPermissionInfo(
        state: ReminderPermissionState.unsupported,
        exactAlarmsGranted: false,
      );
    }

    if (_isAndroidPlatform) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) {
        return const ReminderPermissionInfo(
          state: ReminderPermissionState.unsupported,
          exactAlarmsGranted: false,
        );
      }
      final enabled = await android.areNotificationsEnabled() ?? false;
      final exact = await android.canScheduleExactNotifications() ?? false;
      return ReminderPermissionInfo(
        state: enabled
            ? ReminderPermissionState.granted
            : ReminderPermissionState.denied,
        exactAlarmsGranted: exact,
      );
    }

    if (isIOSPlatform) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios == null) {
        return const ReminderPermissionInfo(
          state: ReminderPermissionState.unsupported,
          exactAlarmsGranted: false,
        );
      }
      final options = await ios.checkPermissions();
      final enabled =
          (options?.isEnabled ?? false) && (options?.isAlertEnabled ?? true);
      return ReminderPermissionInfo(
        state: enabled
            ? ReminderPermissionState.granted
            : ReminderPermissionState.denied,
        exactAlarmsGranted: true,
      );
    }

    return const ReminderPermissionInfo(
      state: ReminderPermissionState.unsupported,
      exactAlarmsGranted: false,
    );
  }

  @override
  Future<ReminderPermissionInfo> requestPermissions() async {
    if (kIsWeb) {
      return const ReminderPermissionInfo(
        state: ReminderPermissionState.unsupported,
        exactAlarmsGranted: false,
      );
    }

    if (_isAndroidPlatform) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) {
        return const ReminderPermissionInfo(
          state: ReminderPermissionState.unsupported,
          exactAlarmsGranted: false,
        );
      }
      final granted = await android.requestNotificationsPermission() ?? false;
      final exact = await android.canScheduleExactNotifications() ?? false;
      if (!granted) {
        final shouldShowRationale =
            await _permissionChannel.invokeMethod<bool>(
              'shouldShowNotificationPermissionRationale',
            ) ??
            true;
        return ReminderPermissionInfo(
          state: shouldShowRationale
              ? ReminderPermissionState.denied
              : ReminderPermissionState.permanentlyDenied,
          exactAlarmsGranted: exact,
        );
      }
      return ReminderPermissionInfo(
        state: ReminderPermissionState.granted,
        exactAlarmsGranted: exact,
      );
    }

    if (isIOSPlatform) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios == null) {
        return const ReminderPermissionInfo(
          state: ReminderPermissionState.unsupported,
          exactAlarmsGranted: false,
        );
      }
      final granted =
          await ios.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
      return ReminderPermissionInfo(
        state: granted
            ? ReminderPermissionState.granted
            : ReminderPermissionState.denied,
        exactAlarmsGranted: true,
      );
    }

    return const ReminderPermissionInfo(
      state: ReminderPermissionState.unsupported,
      exactAlarmsGranted: false,
    );
  }

  @override
  Future<bool> openNotificationSettings() async {
    if (kIsWeb) return false;
    return await _plugin.openAppNotificationSettings() ?? false;
  }

  @override
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledLocalDateTime,
    required String channelName,
    required String channelDescription,
    required String payload,
  }) async {
    if (!_initialized) {
      await initialize();
    } else {
      await refreshLocalTimezone();
    }

    final scheduledDate = tz.TZDateTime(
      tz.local,
      scheduledLocalDateTime.year,
      scheduledLocalDateTime.month,
      scheduledLocalDateTime.day,
      scheduledLocalDateTime.hour,
      scheduledLocalDateTime.minute,
      scheduledLocalDateTime.second,
    );

    var scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
    if (_isAndroidPlatform) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final canExact = await android?.canScheduleExactNotifications() ?? false;
      if (canExact) {
        scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    }

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: scheduleMode,
      payload: payload,
    );
  }

  @override
  Future<void> cancelNotification(int id) async {
    if (!_initialized) {
      await initialize();
    }
    await _plugin.cancel(id: id);
  }

  @override
  Future<List<int>> getPendingNotificationIds() async {
    if (!_initialized) {
      await initialize();
    }
    final pending = await _plugin.pendingNotificationRequests();
    return pending.map((p) => p.id).toList();
  }
}
