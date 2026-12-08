import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_motion.dart';

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.size = AppDimensions.iconButtonSize,
    this.iconSize = 20,
    this.showBadgeDot = false,
    this.backgroundColor = AppColors.surface,
    this.iconColor = AppColors.primaryNavy,
    super.key,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final bool showBadgeDot;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Tooltip(
        message: semanticLabel,
        child: Material(
          color: backgroundColor,
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            hoverColor: AppColors.mutedBlue,
            splashColor: AppColors.mutedBlue,
            child: AnimatedContainer(
              duration: AppMotion.stateChange,
              width: size,
              height: size,
              alignment: Alignment.center,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, size: iconSize, color: iconColor),
                  if (showBadgeDot)
                    Positioned(
                      top: -1,
                      right: -1,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.accentOrange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
