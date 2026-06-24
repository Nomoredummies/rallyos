import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 20;
  static const double radiusXl = 24;

  static const double maxContentWidth = 1280;
  static const double maxAuthWidth = 440;
  static const double sidebarWidth = 260;

  static const EdgeInsets pagePadding = EdgeInsets.all(lg);
  static const EdgeInsets pagePaddingMobile = EdgeInsets.all(md);
  static const EdgeInsets panelPadding = EdgeInsets.all(lg);
  static const EdgeInsets statCardPadding = EdgeInsets.all(md + 4);
}
