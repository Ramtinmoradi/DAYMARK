import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const String headingFamily = 'Mulish';
  static const String bodyFamily = 'Instrument Sans';
  static const String monoFamily = 'Source Code Pro';

  static const TextStyle displayLg = TextStyle(
    fontFamily: headingFamily,
    fontSize: 34,
    fontWeight: FontWeight.w700,
    height: 40 / 34,
    letterSpacing: -0.5,
    color: AppColors.deepNavy,
  );

  static const TextStyle displayLgMobile = TextStyle(
    fontFamily: headingFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.4,
    color: AppColors.deepNavy,
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: headingFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 30 / 24,
    letterSpacing: -0.3,
    color: AppColors.deepNavy,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: headingFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 26 / 20,
    letterSpacing: -0.2,
    color: AppColors.deepNavy,
  );

  static const TextStyle titleLg = TextStyle(
    fontFamily: headingFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 22 / 17,
    letterSpacing: -0.1,
    color: AppColors.deepNavy,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 20 / 15,
    letterSpacing: 0,
    color: AppColors.mainText,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    letterSpacing: 0,
    color: AppColors.mainText,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0,
    color: AppColors.mainText,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.1,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle labelLg = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 18 / 14,
    letterSpacing: 0.1,
    color: AppColors.deepNavy,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 0.2,
    color: AppColors.deepNavy,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 0.3,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle monoSm = TextStyle(
    fontFamily: monoFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
    color: AppColors.onSurfaceVariant,
  );
}
