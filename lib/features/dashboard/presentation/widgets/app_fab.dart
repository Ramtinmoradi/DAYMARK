import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_motion.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../shared/extensions/context_extensions.dart';

class AppFab extends StatefulWidget {
  const AppFab({required this.onPressed, this.semanticLabel, super.key});

  final VoidCallback onPressed;
  final String? semanticLabel;

  @override
  State<AppFab> createState() => _AppFabState();
}

class _AppFabState extends State<AppFab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final label = widget.semanticLabel ?? context.l10n.quickCreateTaskSemantic;
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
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
