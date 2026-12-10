import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onSelected,
          borderRadius: AppRadius.fullAll,
          child: AnimatedContainer(
            duration: AppMotion.stateChange,
            curve: AppMotion.stateChangeCurve,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryNavy : AppColors.surface,
              borderRadius: AppRadius.fullAll,
              border: Border.all(
                color: isSelected ? AppColors.primaryNavy : AppColors.border,
              ),
            ),
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: isSelected
                    ? AppColors.surface
                    : AppColors.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
