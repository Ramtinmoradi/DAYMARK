import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../domain/entities/task.dart';

class TaskMetadataGrid extends StatelessWidget {
  const TaskMetadataGrid({required this.task, super.key});

  final TaskEntity task;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    final reminderText = !task.reminderEnabled
        ? l10n.reminderOff
        : (task.reminderOffsetMinutes == 0
              ? l10n.reminderAtDueTime
              : (task.reminderOffsetMinutes == 60
                    ? l10n.reminderHourBefore
                    : l10n.reminderMinutesBefore(
                        DateTimeUtils.formatInt(
                          task.reminderOffsetMinutes,
                          locale,
                        ),
                      )));

    return Row(
      children: [
        Expanded(
          child: _MetadataCard(
            icon: Icons.schedule_outlined,
            iconColor: AppColors.accentOrange,
            label: l10n.dueDateLabel,
            primaryValue: DateTimeUtils.formatFullDate(task.dueDate, locale),
            secondaryValue: DateTimeUtils.formatDisplayTime(
              task.dueTime,
              locale,
            ),
            secondaryColor: AppColors.onSoftOrange,
            secondaryIsMono: true,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _MetadataCard(
            icon: Icons.notifications_active_outlined,
            iconColor: AppColors.primaryNavy,
            label: l10n.reminderLabel,
            primaryValue: reminderText,
            secondaryValue: l10n.updatedDate(
              DateTimeUtils.formatShortDate(task.updatedAt, locale),
            ),
            secondaryColor: AppColors.onSurfaceVariant,
            secondaryIsMono: false,
          ),
        ),
      ],
    );
  }
}

class _MetadataCard extends StatelessWidget {
  const _MetadataCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.primaryValue,
    required this.secondaryValue,
    required this.secondaryColor,
    required this.secondaryIsMono,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String primaryValue;
  final String secondaryValue;
  final Color secondaryColor;
  final bool secondaryIsMono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            primaryValue,
            style: AppTypography.titleMd.copyWith(
              color: AppColors.deepNavy,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            secondaryValue,
            style:
                (secondaryIsMono ? AppTypography.monoSm : AppTypography.bodySm)
                    .copyWith(
                      color: secondaryColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
          ),
        ],
      ),
    );
  }
}
