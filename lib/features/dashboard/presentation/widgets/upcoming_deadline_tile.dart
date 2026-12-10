import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/enums/task_priority.dart';

class UpcomingDeadlineTile extends StatelessWidget {
  const UpcomingDeadlineTile({
    required this.task,
    required this.projectName,
    required this.onTap,
    super.key,
  });

  final TaskEntity task;
  final String projectName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final isHigh = task.priority == TaskPriority.high;
    final iconBg = isHigh ? AppColors.softOrangeBg : AppColors.mutedBlue;
    final iconColor = isHigh ? AppColors.accentOrange : AppColors.primaryNavy;
    final dateColor = isHigh ? AppColors.onSoftOrange : AppColors.deepNavy;

    final priorityLabel = switch (task.priority) {
      TaskPriority.high => l10n.priorityHigh,
      TaskPriority.medium => l10n.priorityMedium,
      TaskPriority.low => l10n.priorityLow,
    };

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: AppRadius.defaultAll,
                ),
                alignment: Alignment.center,
                child: Icon(
                  isHigh ? Icons.event_note_outlined : Icons.event_outlined,
                  size: 20,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppTypography.titleMd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$projectName · $priorityLabel',
                      style: AppTypography.bodySm,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    DateTimeUtils.formatShortDate(task.dueDate, locale),
                    style: AppTypography.monoSm.copyWith(color: dateColor),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateTimeUtils.formatDisplayTime(task.dueTime, locale),
                    style: AppTypography.bodySm.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
