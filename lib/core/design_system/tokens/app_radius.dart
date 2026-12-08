import 'package:flutter/widgets.dart';

abstract final class AppRadius {
  static const double sm = 8;
  static const double defaultRadius = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 9999;

  static final BorderRadius smAll = BorderRadius.circular(sm);
  static final BorderRadius defaultAll = BorderRadius.circular(defaultRadius);
  static final BorderRadius mdAll = BorderRadius.circular(md);
  static final BorderRadius lgAll = BorderRadius.circular(lg);
  static const BorderRadius xlTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
  static final BorderRadius fullAll = BorderRadius.circular(full);
}
