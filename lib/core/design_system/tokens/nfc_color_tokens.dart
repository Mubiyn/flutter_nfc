import 'package:flutter/material.dart';

abstract final class NfcColorTokens {
  static const Color primary = Color(0xFF00E5C3);
  static const Color primaryDark = Color(0xFF00A896);
  static const Color secondary = Color(0xFF7C4DFF);
  static const Color scanBackdropStart = Color(0xFF0A1628);
  static const Color scanBackdropEnd = Color(0xFF132337);
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color surfaceElevated = Color(0xFF1E293B);
  static const Color textOnDark = Color(0xFFF1F5F9);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color scanFrame = Color(0xFF00E5C3);
  static const Color hexHighlight = Color(0xFF38BDF8);

  static ColorScheme lightScheme() => const ColorScheme(
        brightness: Brightness.light,
        primary: primaryDark,
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFD5FFF5),
        onPrimaryContainer: Color(0xFF003731),
        secondary: secondary,
        onSecondary: Colors.white,
        surface: surfaceLight,
        onSurface: Color(0xFF0F172A),
        onSurfaceVariant: Color(0xFF64748B),
        surfaceContainerHighest: Color(0xFFE2E8F0),
        outline: Color(0xFFCBD5E1),
        error: error,
        onError: Colors.white,
      );

  static ColorScheme darkScheme() => const ColorScheme(
        brightness: Brightness.dark,
        primary: primary,
        onPrimary: Color(0xFF003731),
        primaryContainer: Color(0xFF005048),
        onPrimaryContainer: Color(0xFFD5FFF5),
        secondary: secondary,
        onSecondary: Colors.white,
        surface: surfaceDark,
        onSurface: textOnDark,
        onSurfaceVariant: textMuted,
        surfaceContainerHighest: surfaceElevated,
        outline: Color(0xFF475569),
        error: error,
        onError: Colors.white,
      );
}
