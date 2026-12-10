import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';

class ProjectStatsRow extends StatelessWidget {
  const ProjectStatsRow({
    required this.totalTasks,
    required this.completedTasks,
    required this.progressPercent,
    super.key,
  });

  final int totalTasks;
  final int completedTasks;
  final int progressPercent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final pctStr = DateTimeUtils.formatInt(progressPercent, locale);

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: DateTimeUtils.formatInt(totalTasks, locale),
            label: l10n.totalTasksLabel,
            valueColor: AppColors.deepNavy,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            value: DateTimeUtils.formatInt(completedTasks, locale),
            label: l10n.completedLabel,
            valueColor: AppColors.primaryNavy,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            value: locale == 'fa' ? '$pctStr٪' : '$pctStr%',
            label: l10n.progressLabel,
            valueColor: AppColors.onSoftOrange,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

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
          Text(
            value,
            style: AppTypography.headlineMd.copyWith(
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: AppTypography.bodySm),
        ],
      ),
    );
  }
}
