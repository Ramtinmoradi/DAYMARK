import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.isRequired = false,
    this.leadingIcon,
    this.trailingAction,
    this.maxLines = 1,
    this.enabled = true,
    this.fillColor = AppColors.background,
    this.borderRadius,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.focusNode,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool isRequired;
  final IconData? leadingIcon;
  final Widget? trailingAction;
  final int maxLines;
  final bool enabled;
  final Color fillColor;
  final BorderRadius? borderRadius;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppRadius.defaultAll;
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          RichText(
            text: TextSpan(
              text: label,
              style: AppTypography.labelMd.copyWith(color: AppColors.deepNavy),
              children: isRequired
                  ? [
                      TextSpan(
                        text: ' *',
                        style: AppTypography.labelMd
                            .copyWith(color: AppColors.error),
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          maxLines: maxLines,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: textInputAction,
          style: AppTypography.bodyMd.copyWith(color: AppColors.mainText),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.bodyMd
                .copyWith(color: AppColors.onSurfaceVariant),
            filled: true,
            fillColor: fillColor,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            prefixIcon: leadingIcon != null
                ? Icon(
                    leadingIcon,
                    size: 20,
                    color: AppColors.onSurfaceVariant,
                  )
                : null,
            suffixIcon: trailingAction,
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: hasError ? AppColors.error : AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: hasError ? AppColors.error : AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: hasError ? AppColors.error : AppColors.primaryNavy,
                width: 1.5,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorText!,
            style: AppTypography.bodySm.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
