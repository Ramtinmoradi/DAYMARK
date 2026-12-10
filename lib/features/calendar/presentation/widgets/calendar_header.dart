import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_icon_button.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';

class CalendarHeader extends StatelessWidget {
  const CalendarHeader({
    required this.year,
    required this.month,
    required this.onTodayTap,
    required this.onPreviousMonth,
    required this.onNextMonth,
    super.key,
  });

  final int year;
  final int month;
  final VoidCallback onTodayTap;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.calendarTitle, style: AppTypography.displayLgMobile),
            const SizedBox(height: AppSpacing.xs),
            Text(
              DateTimeUtils.formatMonthYear(year, month, locale),
              style: AppTypography.bodySm,
            ),
          ],
        ),
        Row(
          children: [
            Material(
              color: AppColors.mutedBlue,
              borderRadius: AppRadius.fullAll,
              child: InkWell(
                onTap: onTodayTap,
                borderRadius: AppRadius.fullAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs + 2,
                  ),
                  child: Text(
                    l10n.todayButton,
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.deepNavy,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIconButton(
              icon: isRtl
                  ? Icons.chevron_right_rounded
                  : Icons.chevron_left_rounded,
              semanticLabel: l10n.previousMonthSemantic,
              size: AppDimensions.compactIconButtonSize,
              iconSize: 18,
              onPressed: onPreviousMonth,
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIconButton(
              icon: isRtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              semanticLabel: l10n.nextMonthSemantic,
              size: AppDimensions.compactIconButtonSize,
              iconSize: 18,
              onPressed: onNextMonth,
            ),
          ],
        ),
      ],
    );
  }
}
