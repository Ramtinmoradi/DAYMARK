import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_motion.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/indicators/priority_badge.dart';
import '../../../../core/design_system/widgets/indicators/status_badge.dart';
import '../../../../core/design_system/widgets/indicators/task_checkbox.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../domain/entities/task.dart';
import '../../domain/enums/task_priority.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.projectName,
    required this.onToggle,
    required this.onTap,
    this.showDateWithTime = false,
    super.key,
  });

  final TaskEntity task;
  final String projectName;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final bool showDateWithTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final today = DateTimeUtils.today();
    final isDone = task.isCompleted;
    final isOverdue = task.isOverdue(today);
    final isToday = DateTimeUtils.isSameDay(task.dueDate, today);

    final titleStyle = AppTypography.titleMd.copyWith(
      color: isDone ? AppColors.onSurfaceVariant : AppColors.mainText,
      decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
    );

    final timeColor = isOverdue
        ? AppColors.error
        : (!isDone && task.priority == TaskPriority.high && isToday)
        ? AppColors.onSoftOrange
        : AppColors.onSurfaceVariant;

    final formattedTime = DateTimeUtils.formatDisplayTime(task.dueTime, locale);
    final timeLabel = showDateWithTime
        ? '${DateTimeUtils.formatShortDate(task.dueDate, locale)} · $formattedTime'
        : formattedTime;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        hoverColor: AppColors.background,
        child: AnimatedContainer(
          duration: AppMotion.stateChange,
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.translate(
                offset: const Offset(0, -AppSpacing.sm),
                child: TaskCheckbox(
                  value: isDone,
                  semanticLabel: l10n.toggleTaskSemantic(task.title),
                  onChanged: onToggle,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(task.title, style: titleStyle)),
                        const SizedBox(width: AppSpacing.sm),
                        _buildBadge(isDone, isOverdue),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Text(
                          projectName,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          timeLabel,
                          style: AppTypography.monoSm.copyWith(
                            color: timeColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(bool isDone, bool isOverdue) {
    if (isDone) {
      return const StatusBadge(type: StatusBadgeType.completed);
    }
    if (isOverdue) {
      return const StatusBadge(type: StatusBadgeType.overdue);
    }
    return PriorityBadge(
      level: switch (task.priority) {
        TaskPriority.high => PriorityBadgeLevel.high,
        TaskPriority.medium => PriorityBadgeLevel.medium,
        TaskPriority.low => PriorityBadgeLevel.low,
      },
    );
  }
}
