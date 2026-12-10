import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/enums/task_priority.dart';
import 'calendar_day_cell.dart';

class CalendarMonthGrid extends StatelessWidget {
  const CalendarMonthGrid({
    required this.year,
    required this.month,
    required this.selectedDate,
    required this.tasksByDateKey,
    required this.onDateSelected,
    super.key,
  });

  final int year;
  final int month;
  final DateTime selectedDate;
  final Map<String, List<TaskEntity>> tasksByDateKey;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weekdayHeaders = [
      l10n.weekdaySunShort,
      l10n.weekdayMonShort,
      l10n.weekdayTueShort,
      l10n.weekdayWedShort,
      l10n.weekdayThuShort,
      l10n.weekdayFriShort,
      l10n.weekdaySatShort,
    ];
    final today = DateTimeUtils.today();

    // Sunday = 0, Monday = 1, ..., Saturday = 6
    final firstOfMonth = DateTime(year, month, 1);
    final leadingEmpty = firstOfMonth.weekday % 7;
    final daysInMonth = DateTimeUtils.daysInMonth(year, month);
    final prevMonthDate = DateTime(year, month, 0);
    final prevMonthDays = prevMonthDate.day;

    final cells = <Widget>[];

    for (var i = leadingEmpty - 1; i >= 0; i--) {
      cells.add(
        CalendarDayCell(
          dayNumber: prevMonthDays - i,
          isSelected: false,
          isToday: false,
          isCurrentMonth: false,
          taskCount: 0,
          hasHighPriority: false,
          onTap: null,
        ),
      );
    }

    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final key = DateTimeUtils.toIsoDate(date);
      final dayTasks = tasksByDateKey[key] ?? const [];
      final hasHigh = dayTasks.any(
        (t) => t.priority == TaskPriority.high && !t.isCompleted,
      );

      cells.add(
        CalendarDayCell(
          dayNumber: day,
          isSelected: DateTimeUtils.isSameDay(date, selectedDate),
          isToday: DateTimeUtils.isSameDay(date, today),
          isCurrentMonth: true,
          taskCount: dayTasks.length,
          hasHighPriority: hasHigh,
          onTap: () => onDateSelected(date),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: weekdayHeaders
                .map(
                  (label) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.xs,
            children: cells,
          ),
        ],
      ),
    );
  }
}
