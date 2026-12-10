import 'package:material_ui/material_ui.dart';

import '../../core/design_system/theme/app_colors.dart';
import '../../core/design_system/theme/app_theme_extensions.dart';
import '../../core/design_system/theme/app_typography.dart';
import '../../core/design_system/tokens/app_radius.dart';
import '../../l10n/app_localizations.dart';

extension DaymarkContextExtensions on BuildContext {
  DaymarkColors get daymarkColors =>
      Theme.of(this).extension<DaymarkColors>() ?? DaymarkColors.light;

  DaymarkTypography get daymarkTypography =>
      Theme.of(this).extension<DaymarkTypography>() ??
      DaymarkTypography.standard;

  AppLocalizations get l10n => AppLocalizations.of(this)!;

  String get localeCode => Localizations.localeOf(this).languageCode;

  void showDaymarkToast(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.errorBg : AppColors.successBg,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: const BorderSide(color: AppColors.border),
        ),
        content: Text(
          message,
          style: AppTypography.bodySm.copyWith(
            color: isError ? AppColors.error : AppColors.success,
          ),
        ),
        duration: const Duration(milliseconds: 2500),
      ),
    );
  }
}
