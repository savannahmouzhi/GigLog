import 'package:flutter/material.dart';

/// Core color palette for GigLog's dark editorial aesthetic.
abstract final class AppColors {
  // Backgrounds & Surfaces
  static const Color background = Color(0xFF07070A);
  static const Color surface = Color(0xFF101016);
  static const Color surfaceElevated = Color(0xFF171720);
  static const Color surfaceHighlight = Color(0xFF20202D);
  static const Color surfaceGlass = Color(0xCC14141D);

  // Borders & Dividers
  static const Color border = Color(0xFF262636);
  static const Color borderStrong = Color(0xFF36364D);
  static const Color divider = Color(0xFF1B1B26);

  // Brand Accents (Deep Purple & Muted Violet)
  static const Color purpleDeep = Color(0xFF4C1D95);
  static const Color purplePrimary = Color(0xFF6D28D9);
  static const Color violetAccent = Color(0xFF8B5CF6);
  static const Color violetMuted = Color(0xFFA78BFA);
  static const Color violetSoft = Color(0xFFDDD6FE);
  static const Color violetTint = Color(0x248B5CF6);

  // Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB4B4C7);
  static const Color textMuted = Color(0xFF75758C);
  static const Color textSubtle = Color(0xFF525266);

  // Semantic Status
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color roseAccent = Color(0xFFE879F9);

  // Gradients
  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF7C3AED),
      Color(0xFF5B21B6),
    ],
  );

  static const LinearGradient heroAmbientGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x337C3AED),
      Color(0x144C1D95),
      Color(0x0007070A),
    ],
  );
}
