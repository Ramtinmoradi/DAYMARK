# DAYMARK Brand Assets

## Original Assets

The following original files are used without modification:

| Asset | Path | Format | Dimensions | Intended variant |
| --- | --- | --- | --- | --- |
| Primary logo | `assets/images/daymark-primary-logo.jpeg` | JPEG | 1024 x 1024 | Light |
| App icon | `assets/images/daymark-app-icon.jpeg` | JPEG | 1024 x 1024 | Dark |
| Horizontal logo | `assets/images/daymark-horizontal-logo.jpeg` | JPEG | 1024 x 1024 | Light |

The assets are registered in `pubspec.yaml` and referenced through `lib/core/constants/app_assets.dart`. Their original bytes are not rewritten by the Flutter or Android generation tools.

## Official Colors

- Primary Navy: `#172639`
- Accent Orange: `#DB8E56`
- Brand White: `#F4F5F9`

The primary and horizontal logos retain their light-background artwork. The app icon retains its dark navy-background artwork.

## Usage

- `daymark-primary-logo.jpeg`: native and Flutter startup splash, welcome/onboarding.
- `daymark-horizontal-logo.jpeg`: Profile About section and other suitable horizontal branding areas.
- `daymark-app-icon.jpeg`: Android legacy and adaptive launcher icon source.

All Flutter rendering uses `BoxFit.contain` without color filters, blending, inversion, or recoloring.

## Splash Screens

`flutter_native_splash` generates Android native splash resources using the primary logo on `#F4F5F9`. Android 12+ resources are generated under `values-v31` and `drawable-*`.

The Flutter bootstrap first renders a brand-white splash containing the primary logo, while preserving the native splash. It removes the native splash only after application initialization completes, preventing two consecutive splash screens.

## Android Launcher Icon

`flutter_launcher_icons` generated:

- Legacy mipmap icons for `mdpi`, `hdpi`, `xhdpi`, `xxhdpi`, and `xxxhdpi`.
- Adaptive icon configuration in `mipmap-anydpi-v26/ic_launcher.xml`.
- Adaptive foreground resources in `drawable-*`.
- Adaptive background color `#172639`.

The existing application ID, signing configuration, and unrelated permissions are preserved.

## iOS

No `ios/` directory exists in this repository. No iOS project or AppIcon resources were generated or modified. When an iOS project is added, use `assets/images/daymark-app-icon.jpeg` as the source for its AppIcon appiconset while preserving the existing bundle identifier and signing settings.

## Verification

The asset dimensions and pixel composition were inspected before generation. Generated Android resources were checked for:

- Launcher icon dark navy background.
- Primary-logo splash white/brand-white background.
- Original image aspect ratios and composition.
- No changes to the original source asset files.

Executed verification:

- `flutter analyze`: passed with no issues.
- `flutter test`: passed all tests, including original asset rendering and official color checks.
- `flutter build apk --debug --no-pub`: succeeded and produced `build/app/outputs/flutter-apk/app-debug.apk`.

The native splash and launcher icon were not visually inspected on a physical device or emulator in this session. iOS visual and native verification is not executable because the repository contains no `ios/` directory.
