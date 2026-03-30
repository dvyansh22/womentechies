import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primaryRed = Color(0xFFE23D4D);
  static const Color crimson = Color(0xFFC62839);
  static const Color roseTint = Color(0xFFFFE4E5);
  static const Color midnight = Color(0xFF0F172A);
  static const Color navy = Color(0xFF13294B);
  static const Color slate = Color(0xFF475467);
  static const Color muted = Color(0xFF667085);
  static const Color border = Color(0xFFE4E7EC);
  static const Color softSurface = Color(0xFFF5F7FB);
  static const Color success = Color(0xFF14B87A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF2E90FA);
  static const Color darkBackground = Color(0xFF09111F);
  static const Color darkSurface = Color(0xFF101A2D);
  static const Color darkCard = Color(0xFF16233A);
  static const Color darkBorder = Color(0xFF23314C);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF14213D), Color(0xFF1F3A6D), Color(0xFFE23D4D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFE23D4D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGlow = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF7F9FC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color scoreToColor(double score) {
    if (score >= 80) {
      return success;
    }
    if (score >= 60) {
      return warning;
    }
    return primaryRed;
  }
}
