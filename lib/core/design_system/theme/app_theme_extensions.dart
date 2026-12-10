import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

@immutable
class DaymarkColors extends ThemeExtension<DaymarkColors> {
  const DaymarkColors({
    required this.primaryNavy,
    required this.deepNavy,
    required this.mutedBlue,
    required this.background,
    required this.surface,
    required this.mainText,
    required this.secondaryText,
    required this.onSurfaceVariant,
    required this.border,
    required this.accentOrange,
    required this.softOrangeBg,
    required this.onSoftOrange,
    required this.success,
    required this.successBg,
    required this.error,
    required this.errorBg,
  });

  static const DaymarkColors light = DaymarkColors(
    primaryNavy: AppColors.primaryNavy,
    deepNavy: AppColors.deepNavy,
    mutedBlue: AppColors.mutedBlue,
    background: AppColors.background,
    surface: AppColors.surface,
    mainText: AppColors.mainText,
    secondaryText: AppColors.secondaryText,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    border: AppColors.border,
    accentOrange: AppColors.accentOrange,
    softOrangeBg: AppColors.softOrangeBg,
    onSoftOrange: AppColors.onSoftOrange,
    success: AppColors.success,
    successBg: AppColors.successBg,
    error: AppColors.error,
    errorBg: AppColors.errorBg,
  );

  final Color primaryNavy;
  final Color deepNavy;
  final Color mutedBlue;
  final Color background;
  final Color surface;
  final Color mainText;
  final Color secondaryText;
  final Color onSurfaceVariant;
  final Color border;
  final Color accentOrange;
  final Color softOrangeBg;
  final Color onSoftOrange;
  final Color success;
  final Color successBg;
  final Color error;
  final Color errorBg;

  @override
  DaymarkColors copyWith({
    Color? primaryNavy,
    Color? deepNavy,
    Color? mutedBlue,
    Color? background,
    Color? surface,
    Color? mainText,
    Color? secondaryText,
    Color? onSurfaceVariant,
    Color? border,
    Color? accentOrange,
    Color? softOrangeBg,
    Color? onSoftOrange,
    Color? success,
    Color? successBg,
    Color? error,
    Color? errorBg,
  }) {
    return DaymarkColors(
      primaryNavy: primaryNavy ?? this.primaryNavy,
      deepNavy: deepNavy ?? this.deepNavy,
      mutedBlue: mutedBlue ?? this.mutedBlue,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      mainText: mainText ?? this.mainText,
      secondaryText: secondaryText ?? this.secondaryText,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      border: border ?? this.border,
      accentOrange: accentOrange ?? this.accentOrange,
      softOrangeBg: softOrangeBg ?? this.softOrangeBg,
      onSoftOrange: onSoftOrange ?? this.onSoftOrange,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      error: error ?? this.error,
      errorBg: errorBg ?? this.errorBg,
    );
  }

  @override
  DaymarkColors lerp(covariant ThemeExtension<DaymarkColors>? other, double t) {
    if (other is! DaymarkColors) return this;
    return DaymarkColors(
      primaryNavy: Color.lerp(primaryNavy, other.primaryNavy, t)!,
      deepNavy: Color.lerp(deepNavy, other.deepNavy, t)!,
      mutedBlue: Color.lerp(mutedBlue, other.mutedBlue, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      mainText: Color.lerp(mainText, other.mainText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      accentOrange: Color.lerp(accentOrange, other.accentOrange, t)!,
      softOrangeBg: Color.lerp(softOrangeBg, other.softOrangeBg, t)!,
      onSoftOrange: Color.lerp(onSoftOrange, other.onSoftOrange, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
    );
  }
}

@immutable
class DaymarkTypography extends ThemeExtension<DaymarkTypography> {
  const DaymarkTypography({
    required this.displayLg,
    required this.displayLgMobile,
    required this.headlineLg,
    required this.headlineMd,
    required this.titleLg,
    required this.titleMd,
    required this.bodyLg,
    required this.bodyMd,
    required this.bodySm,
    required this.labelLg,
    required this.labelMd,
    required this.labelSm,
    required this.monoSm,
  });

  static const DaymarkTypography standard = DaymarkTypography(
    displayLg: AppTypography.displayLg,
    displayLgMobile: AppTypography.displayLgMobile,
    headlineLg: AppTypography.headlineLg,
    headlineMd: AppTypography.headlineMd,
    titleLg: AppTypography.titleLg,
    titleMd: AppTypography.titleMd,
    bodyLg: AppTypography.bodyLg,
    bodyMd: AppTypography.bodyMd,
    bodySm: AppTypography.bodySm,
    labelLg: AppTypography.labelLg,
    labelMd: AppTypography.labelMd,
    labelSm: AppTypography.labelSm,
    monoSm: AppTypography.monoSm,
  );

  final TextStyle displayLg;
  final TextStyle displayLgMobile;
  final TextStyle headlineLg;
  final TextStyle headlineMd;
  final TextStyle titleLg;
  final TextStyle titleMd;
  final TextStyle bodyLg;
  final TextStyle bodyMd;
  final TextStyle bodySm;
  final TextStyle labelLg;
  final TextStyle labelMd;
  final TextStyle labelSm;
  final TextStyle monoSm;

  @override
  DaymarkTypography copyWith({
    TextStyle? displayLg,
    TextStyle? displayLgMobile,
    TextStyle? headlineLg,
    TextStyle? headlineMd,
    TextStyle? titleLg,
    TextStyle? titleMd,
    TextStyle? bodyLg,
    TextStyle? bodyMd,
    TextStyle? bodySm,
    TextStyle? labelLg,
    TextStyle? labelMd,
    TextStyle? labelSm,
    TextStyle? monoSm,
  }) {
    return DaymarkTypography(
      displayLg: displayLg ?? this.displayLg,
      displayLgMobile: displayLgMobile ?? this.displayLgMobile,
      headlineLg: headlineLg ?? this.headlineLg,
      headlineMd: headlineMd ?? this.headlineMd,
      titleLg: titleLg ?? this.titleLg,
      titleMd: titleMd ?? this.titleMd,
      bodyLg: bodyLg ?? this.bodyLg,
      bodyMd: bodyMd ?? this.bodyMd,
      bodySm: bodySm ?? this.bodySm,
      labelLg: labelLg ?? this.labelLg,
      labelMd: labelMd ?? this.labelMd,
      labelSm: labelSm ?? this.labelSm,
      monoSm: monoSm ?? this.monoSm,
    );
  }

  @override
  DaymarkTypography lerp(
    covariant ThemeExtension<DaymarkTypography>? other,
    double t,
  ) {
    if (other is! DaymarkTypography) return this;
    return DaymarkTypography(
      displayLg: TextStyle.lerp(displayLg, other.displayLg, t)!,
      displayLgMobile: TextStyle.lerp(
        displayLgMobile,
        other.displayLgMobile,
        t,
      )!,
      headlineLg: TextStyle.lerp(headlineLg, other.headlineLg, t)!,
      headlineMd: TextStyle.lerp(headlineMd, other.headlineMd, t)!,
      titleLg: TextStyle.lerp(titleLg, other.titleLg, t)!,
      titleMd: TextStyle.lerp(titleMd, other.titleMd, t)!,
      bodyLg: TextStyle.lerp(bodyLg, other.bodyLg, t)!,
      bodyMd: TextStyle.lerp(bodyMd, other.bodyMd, t)!,
      bodySm: TextStyle.lerp(bodySm, other.bodySm, t)!,
      labelLg: TextStyle.lerp(labelLg, other.labelLg, t)!,
      labelMd: TextStyle.lerp(labelMd, other.labelMd, t)!,
      labelSm: TextStyle.lerp(labelSm, other.labelSm, t)!,
      monoSm: TextStyle.lerp(monoSm, other.monoSm, t)!,
    );
  }
}
