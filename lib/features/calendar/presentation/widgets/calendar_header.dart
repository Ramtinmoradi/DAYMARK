import 'package:flutter/material.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_icon_button.dart';
import '../../../../core/utils/date_time_utils.dart';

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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Calendar', style: AppTypography.displayLgMobile),
            const SizedBox(height: AppSpacing.xs),
            Text(
              DateTimeUtils.formatMonthYear(year, month),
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
                    'Today',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.deepNavy,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIconButton(
              icon: Icons.chevron_left_rounded,
              semanticLabel: 'Previous month',
              size: AppDimensions.compactIconButtonSize,
              iconSize: 18,
              onPressed: onPreviousMonth,
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIconButton(
              icon: Icons.chevron_right_rounded,
              semanticLabel: 'Next month',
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
