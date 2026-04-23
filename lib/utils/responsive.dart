// lib/utils/responsive.dart
import 'package:flutter/material.dart';

class R {
  static const double _mobile = 600;
  static const double _tablet = 900;

  static bool isMobile(BuildContext ctx)  => MediaQuery.of(ctx).size.width < _mobile;
  static bool isTablet(BuildContext ctx)  => MediaQuery.of(ctx).size.width < _tablet;
  static bool isDesktop(BuildContext ctx) => MediaQuery.of(ctx).size.width >= _tablet;

  static EdgeInsets pagePadding(BuildContext ctx) =>
      isMobile(ctx)
          ? const EdgeInsets.fromLTRB(14, 18, 14, 14)
          : const EdgeInsets.all(28);

  static double gap(BuildContext ctx) => isMobile(ctx) ? 12.0 : 20.0;

  static int kpiCols(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    if (w < _mobile) return 2;
    if (w < _tablet) return 2;
    return 4;
  }

  static double kpiAspect(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    if (w < 360) return 1.1;   // telas muito pequenas
    if (w < 600) return 1.3;   // mobile normal
    if (w < 900) return 1.35;  // tablet
    return 1.4;                // desktop
  }

  static double dialogWidth(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    if (isMobile(ctx)) return w * 0.97;
    if (isTablet(ctx)) return w * 0.80;
    return 580.0;
  }

  static double dialogMaxHeight(BuildContext ctx) {
    final h = MediaQuery.of(ctx).size.height;
    return isMobile(ctx) ? h * 0.90 : h * 0.85;
  }
}
