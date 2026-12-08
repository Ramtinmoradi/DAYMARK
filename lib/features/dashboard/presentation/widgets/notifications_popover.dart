import 'package:flutter/material.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../tasks/domain/entities/task.dart';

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
                'Notifications',
                style: AppTypography.titleMd.copyWith(
                  fontFamily: AppTypography.headingFamily,
                  color: AppColors.deepNavy,
                ),
              ),
              GestureDetector(
                onTap: onMarkAllRead,
                child: Text(
                  'Mark all read',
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
            const Text(
              'All caught up. No pending alerts.',
              style: AppTypography.bodySm,
            )
          else
            ...List.generate(urgentTasks.length, (index) {
              final task = urgentTasks[index];
              final isToday = DateTimeUtils.isSameDay(
                task.dueDate,
                referenceDate,
              );
              final label = isToday
                  ? 'Today · ${task.dueTime}'
                  : '${DateTimeUtils.formatShortDate(task.dueDate)} · ${task.dueTime}';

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
                          '${task.priority.label} · $label',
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
