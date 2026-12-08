import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

enum AppButtonVariant { primary, secondary, destructive, text }

class AppButton extends StatefulWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.leadingIcon,
    this.isLoading = false,
    this.isDisabled = false,
    this.fullWidth = true,
    this.compact = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? leadingIcon;
  final bool isLoading;
  final bool isDisabled;
  final bool fullWidth;
  final bool compact;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  bool get _enabled =>
      !widget.isDisabled && !widget.isLoading && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = switch (widget.variant) {
      AppButtonVariant.primary =>
        _isPressed ? AppColors.deepNavy : AppColors.primaryNavy,
      AppButtonVariant.secondary =>
        _isPressed ? AppColors.border : AppColors.mutedBlue,
      AppButtonVariant.destructive => AppColors.error,
      AppButtonVariant.text => Colors.transparent,
    };

    final foregroundColor = switch (widget.variant) {
      AppButtonVariant.primary => AppColors.surface,
      AppButtonVariant.secondary => AppColors.deepNavy,
      AppButtonVariant.destructive => AppColors.surface,
      AppButtonVariant.text => AppColors.primaryNavy,
    };

    final textStyle = (widget.compact
            ? AppTypography.labelMd
            : AppTypography.labelLg)
        .copyWith(color: foregroundColor);

    final minHeight = widget.compact
        ? AppDimensions.compactButtonHeight
        : AppDimensions.buttonHeight;

    final content = AnimatedScale(
      scale: _isPressed && _enabled ? 0.98 : 1.0,
      duration: AppMotion.stateChange,
      curve: AppMotion.stateChangeCurve,
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        constraints: BoxConstraints(minHeight: minHeight),
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? AppSpacing.md : AppSpacing.xl,
          vertical: widget.compact ? AppSpacing.sm : AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadius.defaultAll,
        ),
        child: Row(
          mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.isLoading) ...[
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foregroundColor,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ] else if (widget.leadingIcon != null) ...[
              Icon(widget.leadingIcon, size: 20, color: foregroundColor),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Text(
                widget.label,
                style: textStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );

    return Opacity(
      opacity: _enabled || widget.isLoading ? 1.0 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _enabled ? widget.onPressed : null,
          onHighlightChanged: (pressed) {
            if (mounted) {
              setState(() => _isPressed = pressed);
            }
          },
          borderRadius: AppRadius.defaultAll,
          child: content,
        ),
      ),
    );
  }
}
