import 'package:flutter/animation.dart';

abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Duration surfaceExit = Duration(milliseconds: 160);

  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve surfaceExitCurve = Cubic(0.3, 0.0, 1.0, 1.0);
}
