# DAYMARK Custom Splash Implementation

## Previous startup flow

The application initialized Flutter bindings and preserved the native splash,
then called `runApp()` with a temporary Flutter splash that used the square
`daymark-primary-logo.jpeg`. It initialized Hive/GetIt and loaded the profile,
called `runApp()` again with `DaymarkApp`, and removed the native splash in a
`finally` block.

The native Android launch resources also displayed generated splash images.
On Android 12+, the launch theme used `android12splash.png`, while older
Android versions displayed `splash.png` over a generated background.

## Changes made

- Added a reusable Flutter splash widget at
  `lib/app/splash/daymark_splash_screen.dart`.
- Replaced the two-root startup flow with one `DaymarkBootstrapApp` root.
- Kept Hive initialization, GetIt registration, profile loading, localization
  selection, initial-route selection, theme setup, and GoRouter unchanged.
- Removed the `flutter_native_splash` runtime dependency and configuration.
- Changed Android launch resources to a solid `#F4F5F9` background with no
  branding image.
- Added a transparent Android 12 launch icon so the system splash does not
  display the app icon or a competing logo.
- Kept the existing Android launch and normal themes and release signing
  configuration unchanged.

## Flutter splash implementation

`DaymarkSplashScreen` uses only Flutter animation APIs:

- 650 ms fade-in using `FadeTransition`.
- Subtle scale from 0.985 to 1.0 using `ScaleTransition`.
- `Curves.easeOutCubic` for restrained motion.
- Exact asset:
  `assets/images/daymark-horizontal-logo.jpeg`.
- `BoxFit.contain`, preserving the original asset dimensions and aspect ratio.
- A responsive maximum width of 280 logical pixels, centered in a safe area.
- `#F4F5F9` background using the existing `AppColors.brandWhite`.
- A one-time completion callback and disposed `AnimationController`.

The source asset is a 1024 x 1024 JPEG whose visible horizontal logo is centered
on a light background. It is rendered without cropping, recoloring, stretching,
or background replacement.

## Startup and navigation integration

`bootstrap()` now:

1. Ensures Flutter bindings.
2. Starts the existing application initialization asynchronously.
3. Calls `runApp()` once with `DaymarkBootstrapApp`.

`DaymarkBootstrapApp` keeps the Flutter splash visible until both:

- Application initialization has completed.
- The entrance animation has completed.

No artificial delay is added. If initialization is slower than the animation,
the splash remains until initialization finishes. If initialization finishes
first, the app waits only for the natural animation duration.

The existing initial route and language are passed unchanged to `DaymarkApp`.
Startup failure remains on the existing storage failure screen. There is no
second `runApp()` call and no duplicate navigation or initialization.

The splash is intentionally UI-only. Future startup checks or onboarding
decisions can be added to `_initializeApplication()` or represented by
additional `BootstrapOutcome` values without rewriting the splash widget.

## Android native splash

The native launch theme now uses only the brand-white color:

- Pre-Android 12: `launch_background.xml` contains one solid color item.
- Android 12+: `windowSplashScreenBackground` is `#F4F5F9`.
- Android 12+: `windowSplashScreenAnimatedIcon` is a transparent 1 x 1 vector.
- Android 12+: `windowSplashScreenIconBackgroundColor` is `#F4F5F9`.
- Both light and dark launch themes use the same brand-white launch background.
- Normal themes also use brand white to avoid a dark or white flash after the
  native launch screen.

The Flutter first frame uses the same background and exact horizontal logo,
so the native-to-Flutter transition is seamless by implementation. The native
system launch screen remains because Android requires it before Flutter can
render.

## Files created or modified

Created:

- `lib/app/splash/daymark_splash_screen.dart`
- `test/app/daymark_splash_screen_test.dart`
- `android/app/src/main/res/drawable/transparent_splash_icon.xml`
- `docs/audits/custom_splash_implementation.md`

Modified:

- `lib/bootstrap.dart`
- `pubspec.yaml`
- `pubspec.lock`
- `android/app/src/main/res/drawable/launch_background.xml`
- `android/app/src/main/res/drawable-v21/launch_background.xml`
- `android/app/src/main/res/values/colors.xml`
- `android/app/src/main/res/values/styles.xml`
- `android/app/src/main/res/values-night/styles.xml`
- `android/app/src/main/res/values-v31/styles.xml`
- `android/app/src/main/res/values-night-v31/styles.xml`

The existing logo assets and release signing configuration were not modified.

## Tests and verification

Focused tests verify:

- The exact horizontal logo asset is displayed.
- `BoxFit.contain` is preserved.
- The splash background is `#F4F5F9`.
- Fade and scale animation completes once.
- Startup and animation must both complete before navigation.
- The ready destination is built once.

The project-level verification commands are:

- `dart format .`
- `flutter analyze`
- `flutter test`
- `flutter build apk --debug`
- `flutter build apk --release`

Actual results:

- `dart format .`: passed, 0 files changed.
- `flutter analyze`: passed with no issues.
- `flutter test`: passed all 67 tests.
- `flutter build apk --debug`: passed.
- `flutter build apk --release`: passed, producing a 59.9 MB APK.

The existing Kotlin Gradle Plugin migration warning remains informational.
The existing release build continues to use the repository's local debug
signing configuration.

## Remaining limitations

- Native Android behavior and the exact visual handoff require a physical device
  or emulator to verify.
- Android OEM launch-screen behavior can vary.
- The 650 ms animation is a fixed UI timing and does not add a startup delay.
