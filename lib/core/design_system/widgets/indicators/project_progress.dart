import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';

class ProjectProgress extends StatelessWidget {
  const ProjectProgress({
    required this.progress,
    this.height = 8,
    this.trackColor = AppColors.mutedBlue,
    this.fillColor,
    this.isLowProgress = false,
    super.key,
  });

  final double progress;
  final double height;
  final Color trackColor;
  final Color? fillColor;
  final bool isLowProgress;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final resolvedFill =
        fillColor ??
        (isLowProgress ? AppColors.accentOrange : AppColors.primaryNavy);

    return ClipRRect(
      borderRadius: AppRadius.fullAll,
      child: Container(
        height: height,
        width: double.infinity,
        color: trackColor,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: clamped,
            child: AnimatedContainer(
              duration: AppMotion.surfaceEnter,
              curve: AppMotion.surfaceEnterCurve,
              height: height,
              decoration: BoxDecoration(
                color: resolvedFill,
                borderRadius: AppRadius.fullAll,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
