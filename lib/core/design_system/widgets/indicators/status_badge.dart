import 'package:material_ui/material_ui.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

enum StatusBadgeType { inProgress, completed, overdue }

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.type, this.completedLabel, super.key});

  final StatusBadgeType type;
  final String? completedLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (bg, fg, label) = switch (type) {
      StatusBadgeType.completed => (
        AppColors.successBg,
        AppColors.success,
        completedLabel ?? l10n.statusDone,
      ),
      StatusBadgeType.inProgress => (
        AppColors.mutedBlue,
        AppColors.deepNavy,
        l10n.statusInProgress,
      ),
      StatusBadgeType.overdue => (
        AppColors.errorBg,
        AppColors.error,
        l10n.statusOverdue,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.fullAll),
      child: Text(label, style: AppTypography.labelMd.copyWith(color: fg)),
    );
  }
}
