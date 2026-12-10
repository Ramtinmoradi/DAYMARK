import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/indicators/project_progress.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../domain/entities/project_with_stats.dart';
import '../../domain/enums/project_category.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({required this.item, required this.onTap, super.key});

  final ProjectWithStats item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final pct = item.progressPercent;
    final pctStr = DateTimeUtils.formatInt(pct, locale);
    final badgeBg = item.isCompleted
        ? AppColors.successBg
        : (item.isLowProgress ? AppColors.softOrangeBg : AppColors.mutedBlue);
    final badgeFg = item.isCompleted
        ? AppColors.success
        : (item.isLowProgress ? AppColors.onSoftOrange : AppColors.deepNavy);

    final categoryLabel = switch (item.project.category) {
      ProjectCategory.product => l10n.categoryProduct,
      ProjectCategory.client => l10n.categoryClient,
      ProjectCategory.internal => l10n.categoryInternal,
    };

    final dueLabel = item.project.dueDate != null
        ? l10n.dueDateShort(
            DateTimeUtils.formatShortDate(item.project.dueDate!, locale),
          )
        : l10n.dueTbd;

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
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          categoryLabel,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(item.project.name, style: AppTypography.titleLg),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: AppRadius.fullAll,
                    ),
                    child: Text(
                      locale == 'fa' ? '$pctStr٪' : '$pctStr%',
                      style: AppTypography.monoSm.copyWith(color: badgeFg),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ProjectProgress(
                progress: item.progressRatio,
                isLowProgress: item.isLowProgress,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.tasksCompletedCount(
                      DateTimeUtils.formatInt(item.completedTasks, locale),
                      DateTimeUtils.formatInt(item.totalTasks, locale),
                    ),
                    style: AppTypography.bodySm.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(dueLabel, style: AppTypography.monoSm),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
