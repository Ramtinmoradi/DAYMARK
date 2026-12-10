import 'package:material_ui/material_ui.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

enum PriorityBadgeLevel { low, medium, high }

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({
    required this.level,
    this.horizontalPadding = AppSpacing.sm,
    super.key,
  });

  final PriorityBadgeLevel level;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (bg, fg, border, label) = switch (level) {
      PriorityBadgeLevel.high => (
        AppColors.softOrangeBg,
        AppColors.onSoftOrange,
        null,
        l10n.priorityHigh,
      ),
      PriorityBadgeLevel.medium => (
        AppColors.mutedBlue,
        AppColors.deepNavy,
        null,
        l10n.priorityMedium,
      ),
      PriorityBadgeLevel.low => (
        AppColors.background,
        AppColors.onSurfaceVariant,
        AppColors.border,
        l10n.priorityLow,
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.fullAll,
        border: border != null ? Border.all(color: border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (level == PriorityBadgeLevel.high) ...[
            const Icon(
              Icons.flag_outlined,
              size: 14,
              color: AppColors.accentOrange,
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(label, style: AppTypography.labelMd.copyWith(color: fg)),
        ],
      ),
    );
  }
}
