import 'package:material_ui/material_ui.dart';

import '../tokens/app_radius.dart';
import 'app_colors.dart';
import 'app_theme_extensions.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryNavy,
      onPrimary: AppColors.brandWhite,
      primaryContainer: AppColors.mutedBlue,
      onPrimaryContainer: AppColors.deepNavy,
      secondary: AppColors.onSurfaceVariant,
      onSecondary: AppColors.surface,
      secondaryContainer: AppColors.softOrangeBg,
      onSecondaryContainer: AppColors.onSoftOrange,
      error: AppColors.error,
      onError: AppColors.surface,
      errorContainer: AppColors.errorBg,
      onErrorContainer: AppColors.error,
      surface: AppColors.surface,
      onSurface: AppColors.mainText,
      surfaceContainerHighest: AppColors.background,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
    );

    const textTheme = TextTheme(
      displayLarge: AppTypography.displayLg,
      displayMedium: AppTypography.displayLgMobile,
      headlineLarge: AppTypography.headlineLg,
      headlineMedium: AppTypography.headlineMd,
      titleLarge: AppTypography.titleLg,
      titleMedium: AppTypography.titleMd,
      bodyLarge: AppTypography.bodyLg,
      bodyMedium: AppTypography.bodyMd,
      bodySmall: AppTypography.bodySm,
      labelLarge: AppTypography.labelLg,
      labelMedium: AppTypography.labelMd,
      labelSmall: AppTypography.labelSm,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTypography.bodyFamily,
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      extensions: const [DaymarkColors.light, DaymarkTypography.standard],
    );
  }
}
