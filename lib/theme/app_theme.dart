import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const bg = Color(0xFF0A0E1A);
  static const surface = Color(0xFF0F172A);
  static const line = Color(0x331E293B);
  static const text = Color(0xFFF5F7FA);
  static const muted = Color(0xFF94A3B8);
  static const cyan = Color(0xFF00D9F5);
  static const purple = Color(0xFF8B7BFF);
  static const green = Color(0xFF22C55E);
  static const gradientEnd = Color(0xFF6366F1);
  static const panelA = Color(0xFF1E293B);
  static const panelB = Color(0xFF0F172A);
  static const tagText = Color(0xFFCBD5E1);
  static const accentBlue = Color(0xFF3B82F6);
  static const accentPurple = Color(0xFF8B7BFF);
  static const cardGradientStart = Color(0xFF1E293B);
  static const cardGradientEnd = Color(0xFF0F172A);
}

extension ColorOpacity on Color {
  /// Returns this colour with the given opacity (0.0 - 1.0).
  Color o(double opacity) => withAlpha((opacity * 255).round());
}

class AppText {
  AppText._();

  static TextStyle display({
    double size = 16,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.text,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.sora(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.text,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height ?? 1.5,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
    );
  }

  static TextStyle mono({
    double size = 12,
    Color color = AppColors.text,
    double? height,
  }) {
    return GoogleFonts.robotoMono(fontSize: size, color: color, height: height);
  }
}

ThemeData buildTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.cyan,
      surface: AppColors.surface,
    ),
  );
}