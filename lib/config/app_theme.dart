// lib/config/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand & Aesthetic Colors matching the reference screenshot
  static const Color bgPrimary = Color(0xFF141518);
  static const Color bgSecondary = Color(0xFF1B1C22);
  static const Color cardBg = Color(0xFF1F2026);
  static const Color cardBgSelected = Color(0xFF1E2638);
  static const Color cardBorder = Color(0xFF282A33);
  static const Color cardBorderLight = Color(0xFF333644);

  // Tab & Pill Colors
  static const Color pillBg = Color(0xFF252730);
  static const Color pillActive = Color(0xFF323542);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9E9EA7);
  static const Color textMuted = Color(0xFF636573);

  // Chart & Accent Colors
  static const Color chartGoldLine = Color(0xFFD4AF37);
  static const Color chartGoldGradientTop = Color(0x66C8A951);
  static const Color chartGoldGradientBottom = Color(0x00C8A951);

  static const Color chartBlueLine = Color(0xFF5B93E8);
  static const Color chartBlueGradientTop = Color(0x665B93E8);
  static const Color chartBlueGradientBottom = Color(0x005B93E8);

  static const Color chartTealLine = Color(0xFF26A69A);
  static const Color chartTealGradientTop = Color(0x6626A69A);
  static const Color chartTealGradientBottom = Color(0x0026A69A);

  static const Color accentBlue = Color(0xFF5B93E8);
  static const Color accentGold = Color(0xFFFFD54F);
  static const Color accentGreen = Color(0xFF4CAF50);
  static const Color accentOrange = Color(0xFFFF9800);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.inter().fontFamily,
      scaffoldBackgroundColor: bgPrimary,
      primaryColor: accentBlue,
      canvasColor: bgPrimary,
      cardColor: cardBg,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentGold,
        surface: cardBg,
      ),
      dividerColor: cardBorder,
    );
  }
}
