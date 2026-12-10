import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/enums/task_priority.dart';

class NotificationsPopover extends StatelessWidget {
  const NotificationsPopover({
    required this.urgentTasks,
    required this.referenceDate,
    required this.onMarkAllRead,
    required this.onSelectTask,
    super.key,
  });

  final List<TaskEntity> urgentTasks;
  final DateTime referenceDate;
  final VoidCallback onMarkAllRead;
  final ValueChanged<TaskEntity> onSelectTask;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    return Container(
      width: 288,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.overlayShadowTint,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.notificationsTitle,
                style: AppTypography.titleMd.copyWith(
                  fontFamily: AppTypography.headingFamily,
                  color: AppColors.deepNavy,
                ),
              ),
              GestureDetector(
                onTap: onMarkAllRead,
                child: Text(
                  l10n.markAllRead,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.primaryNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(color: AppColors.border),
          const SizedBox(height: AppSpacing.sm),
          if (urgentTasks.isEmpty)
            Text(l10n.notificationsAllCaughtUp, style: AppTypography.bodySm)
          else
            ...List.generate(urgentTasks.length, (index) {
              final task = urgentTasks[index];
              final isToday = DateTimeUtils.isSameDay(
                task.dueDate,
                referenceDate,
              );
              final timeText = DateTimeUtils.formatDisplayTime(
                task.dueTime,
                locale,
              );
              final label = isToday
                  ? l10n.todayWithTime(timeText)
                  : '${DateTimeUtils.formatShortDate(task.dueDate, locale)} · $timeText';
              final priorityLabel = switch (task.priority) {
                TaskPriority.high => l10n.priorityHigh,
                TaskPriority.medium => l10n.priorityMedium,
                TaskPriority.low => l10n.priorityLow,
              };

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (index > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  InkWell(
                    onTap: () => onSelectTask(task),
                    borderRadius: AppRadius.smAll,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.mainText,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '$priorityLabel · $label',
                          style: AppTypography.monoSm.copyWith(
                            color: AppColors.onSoftOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }
}
