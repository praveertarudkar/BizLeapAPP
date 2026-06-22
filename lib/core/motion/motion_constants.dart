import 'package:flutter/material.dart';

class MotionConstants {
  // Durations
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration verySlow = Duration(milliseconds: 800);

  // Curves
  static const Curve premiumCurve = Curves.easeOutQuint;
  static const Curve elasticCurve = Curves.easeOutBack;
  static const Curve smoothCurve = Curves.easeInOutCubic;

  // Scales
  static const double pressedScale = 0.96;
  static const double hoverScale = 1.02;
}
