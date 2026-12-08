import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

class TaskCheckbox extends StatelessWidget {
  const TaskCheckbox({
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.strikethroughOnChecked = true,
    this.enabled = true,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? semanticLabel;
  final bool strikethroughOnChecked;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final box = AnimatedContainer(
      duration: AppMotion.stateChange,
      curve: AppMotion.stateChangeCurve,
      width: AppDimensions.checkboxSize,
      height: AppDimensions.checkboxSize,
      decoration: BoxDecoration(
        color: value ? AppColors.primaryNavy : AppColors.surface,
        borderRadius: AppRadius.smAll,
        border: Border.all(
          color: value ? AppColors.primaryNavy : AppColors.border,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: value
          ? const Icon(
              Icons.check_rounded,
              size: 14,
              color: AppColors.surface,
            )
          : null,
    );

    final hitTarget = Semantics(
      checked: value,
      label: semanticLabel ?? label ?? 'Toggle task completion',
      child: InkWell(
        onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
        borderRadius: AppRadius.smAll,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: box,
        ),
      ),
    );

    if (label == null) {
      return hitTarget;
    }

    return InkWell(
      onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
      borderRadius: AppRadius.smAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: box,
            ),
            Expanded(
              child: Text(
                label!,
                style: AppTypography.bodyMd.copyWith(
                  color: value && strikethroughOnChecked
                      ? AppColors.onSurfaceVariant
                      : AppColors.mainText,
                  decoration: value && strikethroughOnChecked
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
