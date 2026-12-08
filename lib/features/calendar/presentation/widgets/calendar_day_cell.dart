import 'package:flutter/material.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_motion.dart';

class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    required this.dayNumber,
    required this.isSelected,
    required this.isToday,
    required this.isCurrentMonth,
    required this.taskCount,
    required this.hasHighPriority,
    required this.onTap,
    super.key,
  });

  final int dayNumber;
  final bool isSelected;
  final bool isToday;
  final bool isCurrentMonth;
  final int taskCount;
  final bool hasHighPriority;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!isCurrentMonth) {
      return SizedBox(
        height: AppDimensions.minTouchTarget,
        child: Center(
          child: Text(
            '$dayNumber',
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    }

    final bg = isSelected
        ? AppColors.primaryNavy
        : (isToday ? AppColors.mutedBlue : Colors.transparent);
    final textColor = isSelected
        ? AppColors.surface
        : (isToday ? AppColors.deepNavy : AppColors.mainText);

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Day $dayNumber',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          height: AppDimensions.minTouchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: AppMotion.stateChange,
              width: AppDimensions.calendarDaySize,
              height: AppDimensions.calendarDaySize,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: !isSelected && isToday
                    ? Border.all(color: AppColors.primaryNavy)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$dayNumber',
                    style: AppTypography.bodyMd.copyWith(
                      color: textColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (taskCount > 0 && !isSelected)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: hasHighPriority
                                  ? AppColors.accentOrange
                                  : AppColors.primaryNavy,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (taskCount > 1) ...[
                            const SizedBox(width: 2),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryNavy,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
