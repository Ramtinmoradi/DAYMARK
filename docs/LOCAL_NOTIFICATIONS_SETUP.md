# DAYMARK V1 — Local Notifications Platform Setup Guide

DAYMARK V1 uses **`flutter_local_notifications` (`^23.0.4`)**, **`flutter_timezone` (`^5.1.1`)**, and **`timezone` (`^0.11.2`)** for 100% offline, device-local scheduled task reminders.

Because `android/` and `ios/` platform directories are maintained locally outside this source-only deliverable, apply the following merge-safe platform configuration in your local repository before building.

---

## 1. Android Configuration

### A. Core Library Desugaring & Java 17 (`android/app/build.gradle` or `build.gradle.kts`)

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

Add these permissions inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<!-- Optional: only needed if you want exact alarm scheduling on Android 12+ -->
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
```

Inside `<application>`, register the `flutter_local_notifications` scheduled & boot receivers so scheduled reminders survive device reboots:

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

---

## 2. iOS Configuration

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
- **Non-Blocking Persistence**: If notification permissions are denied, tasks are still saved to Hive and a localized inline banner offers a shortcut to open device notification settings (`openAppNotificationSettings()`).
- **Lifecycle Reconciliation**: `DaymarkApp` (`WidgetsBindingObserver`) triggers `ReconcileReminders` on startup and app resume (`AppLifecycleState.resumed`) to handle timezone/DST shifts, cleared OS notifications, and language changes.
- **Tap Routing**: Tapping a notification (warm or cold launch) routes directly to `/tasks/:id`.
