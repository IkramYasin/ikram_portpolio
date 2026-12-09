import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Strict 3-color Linear-inspired palette:
/// 1) Neutral dark background (#0A0A0A)
/// 2) Subtle card surface (#141416) & muted borders/grays
/// 3) Primary brand accent (#00D9F5)
class AppColors {
  AppColors._();

  static const bg = Color(0xFF0A0A0A);
  static const surface = Color(0xFF141416);
  static const surfaceElevated = Color(0xFF1B1B1F);
  static const line = Color(0xFF26262C);
  static const text = Color(0xFFF5F7FA);
  static const muted = Color(0xFF94A3B8);
  static const cyan = Color(0xFF00D9F5);

  // Semantic feedback tones
  static const green = Color(0xFF22C55E);
  static const danger = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);

  // Compatibility tokens mapped to the Linear palette
  static const purple = Color(0xFF00D9F5);
  static const gradientEnd = Color(0xFF38BDF8);
  static const panelA = Color(0xFF161619);
  static const panelB = Color(0xFF111113);
  static const tagText = Color(0xFFCBD5E1);
  static const accentBlue = Color(0xFF00D9F5);
  static const accentPurple = Color(0xFF00D9F5);
  static const cardGradientStart = Color(0xFF161619);
  static const cardGradientEnd = Color(0xFF111113);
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
  final baseBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AppColors.line),
  );

  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.cyan,
      onPrimary: Color(0xFF051318),
      surface: AppColors.surface,
      onSurface: AppColors.text,
      error: AppColors.danger,
      outline: AppColors.line,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.bg,
      labelStyle: AppText.body(size: 13, color: AppColors.muted),
      hintStyle: AppText.body(size: 13, color: AppColors.muted.o(.6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.cyan, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.cyan,
        foregroundColor: const Color(0xFF051318),
        textStyle: AppText.body(size: 13, weight: FontWeight.w700),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.line),
        textStyle: AppText.body(size: 13, weight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceElevated,
      contentTextStyle: AppText.body(size: 13, color: AppColors.text),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.line),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    dividerColor: AppColors.line,
  );
}
