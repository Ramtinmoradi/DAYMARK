import 'package:flutter/material.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_motion.dart';
import '../../../../core/design_system/tokens/app_radius.dart';

class AppFab extends StatefulWidget {
  const AppFab({
    required this.onPressed,
    this.semanticLabel = 'Quick create task',
    super.key,
  });

  final VoidCallback onPressed;
  final String semanticLabel;

  @override
  State<AppFab> createState() => _AppFabState();
}

class _AppFabState extends State<AppFab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: Tooltip(
        message: widget.semanticLabel,
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1.0,
          duration: AppMotion.stateChange,
          curve: AppMotion.stateChangeCurve,
          child: Material(
            color: _pressed ? AppColors.deepNavy : AppColors.primaryNavy,
            borderRadius: AppRadius.lgAll,
            elevation: 2,
            shadowColor: AppColors.overlayShadowTint,
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (v) {
                if (mounted) setState(() => _pressed = v);
              },
              borderRadius: AppRadius.lgAll,
              child: const SizedBox(
                width: AppDimensions.fabSize,
                height: AppDimensions.fabSize,
                child: Icon(
                  Icons.add_rounded,
                  size: 26,
                  color: AppColors.surface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
