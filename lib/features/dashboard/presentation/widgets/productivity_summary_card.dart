import 'package:flutter/material.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/indicators/project_progress.dart';

class ProductivitySummaryCard extends StatelessWidget {
  const ProductivitySummaryCard({
    required this.completedCount,
    required this.totalCount,
    required this.progressPercent,
    required this.remainingCount,
    required this.nextTaskTime,
    super.key,
  });

  final int completedCount;
  final int totalCount;
  final int progressPercent;
  final int remainingCount;
  final String? nextTaskTime;

  @override
  Widget build(BuildContext context) {
    final nextLabel = nextTaskTime != null
        ? 'Next: $nextTaskTime'
        : (totalCount > 0 ? 'All clear' : 'No tasks');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.deepNavy,
        borderRadius: AppRadius.lgAll,
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowTint,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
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
                      'Daily Productivity',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.mutedBlue,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$completedCount of $totalCount tasks done',
                      style: AppTypography.headlineMd.copyWith(
                        color: AppColors.surface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryNavy,
                  borderRadius: AppRadius.fullAll,
                  border: Border.all(
                    color: AppColors.mutedBlue.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  '$progressPercent%',
                  style: AppTypography.monoSm.copyWith(
                    color: AppColors.surface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ProjectProgress(
            progress: totalCount > 0 ? completedCount / totalCount : 0.0,
            height: 10,
            trackColor: AppColors.primaryNavy,
            fillColor: AppColors.accentOrange,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$remainingCount remaining today',
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.mutedBlue,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                nextLabel,
                style: AppTypography.monoSm.copyWith(
                  color: AppColors.mutedBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
