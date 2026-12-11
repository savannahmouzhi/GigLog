import 'package:flutter/material.dart';

/// Spacing, radii, and responsive breakpoint tokens on a 4pt grid.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const double screenHorizontal = 20;
  static const double bottomNavClearance = 104;

  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusXl = 28;
  static const double radiusPill = 999;

  /// Returns responsive horizontal padding scaled slightly for wider screens.
  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 760) return 36;
    if (width >= 520) return 28;
    return screenHorizontal;
  }

  /// Determines grid column count based on viewport width.
  static int gridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }
}
