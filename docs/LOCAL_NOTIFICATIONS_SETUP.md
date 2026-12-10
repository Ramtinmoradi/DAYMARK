# DAYMARK V1 — Local Notifications Platform Setup Guide

DAYMARK V1 uses **`flutter_local_notifications` (`^23.0.4`)**, **`flutter_timezone` (`^5.1.1`)**, and **`timezone` (`^0.11.2`)** for 100% offline, device-local scheduled task reminders.

The repository contains an Android platform directory but no iOS directory. The Android configuration below is already present in source; iOS integration requires a separately maintained native project.

---

## 1. Android Configuration

### A. Core Library Desugaring & Java 17 (`android/app/build.gradle.kts`)

`flutter_local_notifications` v23 requires Java 17, core library desugaring enabled, and `compileSdk` 35+ (or 37 per plugin recommendations):

```kotlin
// android/app/build.gradle.kts
android {
    compileSdk = 37

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

### B. Permissions & Boot Receivers (`android/app/src/main/AndroidManifest.xml`)

The following permissions are present inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
```

Inside `<application>`, the `flutter_local_notifications` scheduled and boot receivers are registered so persisted schedules survive device reboots:

```xml
<receiver
    android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver
    android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED" />
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON" />
    </intent-filter>
</receiver>
```

> **Exact vs. Inexact Alarm Strategy**: `LocalNotificationDataSourceImpl` checks `canScheduleExactNotifications()` at schedule time. If exact alarms are granted, it uses `AndroidScheduleMode.exactAllowWhileIdle`; otherwise it automatically falls back to `AndroidScheduleMode.inexactAllowWhileIdle` without crashing or blocking task creation.

### C. Permission Rationale

`MainActivity` exposes a method channel that reports whether Android should still show the notification permission rationale. A normal denial is classified as `denied`; a denial with no rationale is classified as `permanentlyDenied`.

---

## 2. iOS Configuration

No `ios/` directory exists in this repository. Do not generate or overwrite native scaffolding as part of this project. When an iOS project is introduced, apply the integration below and verify it on a device.

### A. `ios/Runner/AppDelegate.swift`

Register the foreground notification delegate so `flutter_local_notifications` can handle notification taps and foreground presentation:

```swift
import Flutter
import UIKit
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
      GeneratedPluginRegistrant.register(with: registry)
    }

    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### B. iOS 64 Pending Notification Limit

iOS enforces a hard OS limit of **64** pending local notifications per app. `ReminderTimeCalculator.prioritizeUpcoming` automatically reserves up to **60** slots (`AppConstants.maxIosPendingNotifications`) sorted chronologically by soonest reminder time during reconciliation (`ReconcileReminders`), ensuring the highest-priority upcoming reminders are always scheduled.

---

## 3. Runtime Behavior Summary

- **No Startup Permission Prompt**: Permissions are requested contextually only when the user creates, edits, or restores a task with `reminderEnabled = true`, or taps `Enable Notifications` in Profile.
- **Permission States**: `notRequested`, `granted`, `denied`, `permanentlyDenied`, and `unsupported` are represented separately.
- **Non-Blocking Persistence**: If notification permissions are denied, tasks are still saved to Hive and a localized inline banner offers a shortcut to open device notification settings (`openAppNotificationSettings()`).
- **Lifecycle Reconciliation**: `DaymarkApp` (`WidgetsBindingObserver`) triggers `ReconcileReminders` on startup and app resume (`AppLifecycleState.resumed`) to handle timezone/DST shifts, cleared OS notifications, and language changes.
- **Tap Routing**: Tapping a notification (warm or cold launch) routes directly to `/tasks/:id`.
- **Failure Reporting**: Scheduling, cancellation, reconciliation, and permission failures are surfaced rather than reported as silent success.
