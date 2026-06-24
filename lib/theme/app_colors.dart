import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFFF4F7FC);
  static const backgroundTint = Color(0xFFEEF3FB);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF8FAFC);
  static const surfaceElevated = Color(0xFFFCFDFF);

  static const navy = Color(0xFF0B1220);
  static const navyMid = Color(0xFF0F172A);
  static const navyLight = Color(0xFF1E293B);
  static const sidebar = Color(0xFF0B1220);
  static const sidebarBorder = Color(0xFF1E293B);

  static const accent = Color(0xFF2563EB);
  static const accentBright = Color(0xFF3B82F6);
  static const accentLight = Color(0xFFDBEAFE);
  static const accentSoft = Color(0xFFEFF6FF);
  static const accentHover = Color(0xFF1D4ED8);
  static const accentGlow = Color(0x332563EB);

  static const purple = Color(0xFF7C3AED);
  static const purpleLight = Color(0xFFEDE9FE);
  static const purpleSoft = Color(0xFFF5F3FF);

  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const textTertiary = Color(0xFF94A3B8);
  static const textOnDark = Color(0xFFF8FAFC);
  static const textOnDarkMuted = Color(0xFF94A3B8);

  static const border = Color(0xFFE2E8F0);
  static const borderLight = Color(0xFFEEF2F7);
  static const borderFocus = Color(0xFFCBD5E1);

  static const success = Color(0xFF16A34A);
  static const successBg = Color(0xFFDCFCE7);
  static const warning = Color(0xFFD97706);
  static const warningBg = Color(0xFFFEF3C7);
  static const error = Color(0xFFDC2626);
  static const errorBg = Color(0xFFFEE2E2);
  static const info = Color(0xFF2563EB);
  static const infoBg = Color(0xFFDBEAFE);

  static const shadow = Color(0x0A0F172A);
  static const shadowMedium = Color(0x140F172A);
  static const shadowStrong = Color(0x240F172A);

  static LinearGradient get pageGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [backgroundTint, background, Color(0xFFF8FAFC)],
        stops: [0.0, 0.45, 1.0],
      );

  static LinearGradient get heroGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [navy, navyMid, Color(0xFF162033)],
      );

  static LinearGradient get sidebarGradient => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [sidebar, Color(0xFF0D1526)],
      );

  static LinearGradient get brandGradient => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [accent, purple],
      );

  static LinearGradient get brandGradientDiagonal => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accent, purple],
      );

  static LinearGradient get authMarketingGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1E3A8A), accent, purple],
        stops: [0.0, 0.55, 1.0],
      );

  static LinearGradient moduleAccentGradient(Color color) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withValues(alpha: 0.16),
          color.withValues(alpha: 0.04),
        ],
      );

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: shadow,
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: shadow.withValues(alpha: 0.05),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get statCardShadow => [
        BoxShadow(
          color: accentGlow,
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: shadowMedium,
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: shadowStrong,
          blurRadius: 32,
          offset: const Offset(0, 12),
        ),
      ];
}
