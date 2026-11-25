// lib/config/app_theme.dart
// Xiaomi (HyperOS) Weather inspired design system:
// full-screen sky gradient driven by the current weather condition,
// translucent "frosted glass" cards and thin, light typography.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Current OpenWeatherMap icon code (e.g. "01d", "10n").
  // Every tab listens to this so the whole app shares the same sky.
  static final ValueNotifier<String> condition = ValueNotifier<String>('02d');

  // Surfaces (screens are transparent so the gradient shows through)
  static const Color bgPrimary = Color(0x00000000);
  static const Color bgSecondary = Color(0x24FFFFFF); // glass card
  static const Color cardBg = Color(0x24FFFFFF);
  static const Color cardBgSelected = Color(0x3DFFFFFF);
  static const Color cardBorder = Color(0x1FFFFFFF);
  static const Color cardBorderLight = Color(0x2EFFFFFF);
  static const Color sheetBg = Color(0xFF1E2A3A); // solid bottom sheets

  // Pills & tabs
  static const Color pillBg = Color(0x1AFFFFFF);
  static const Color pillActive = Color(0x40FFFFFF);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF);
  static const Color textMuted = Color(0x80FFFFFF);

  // Accents
  static const Color accentBlue = Color(0xFF4FC3F7);
  static const Color accentGold = Color(0xFFFFD54F);
  static const Color accentGreen = Color(0xFF69F0AE);
  static const Color accentOrange = Color(0xFFFFB74D);

  static List<Color> gradientFor(String code) {
    final night = code.endsWith('n');
    final group = code.length >= 2 ? code.substring(0, 2) : '02';
    switch (group) {
      case '01': // clear
        return night
            ? const [Color(0xFF0B1630), Color(0xFF243B63)]
            : const [Color(0xFF2F80ED), Color(0xFF6FB1FC)];
      case '02': // few clouds
        return night
            ? const [Color(0xFF141E33), Color(0xFF34496B)]
            : const [Color(0xFF3D7FD6), Color(0xFF8AB8EB)];
      case '03':
      case '04': // cloudy / overcast
        return night
            ? const [Color(0xFF1B2230), Color(0xFF3B4658)]
            : const [Color(0xFF5E7E9E), Color(0xFF97AEC4)];
      case '09':
      case '10': // rain
        return night
            ? const [Color(0xFF161D29), Color(0xFF34404F)]
            : const [Color(0xFF3F5468), Color(0xFF6F8394)];
      case '11': // thunderstorm
        return const [Color(0xFF1E1F33), Color(0xFF46476B)];
      case '13': // snow
        return night
            ? const [Color(0xFF2A3A52), Color(0xFF5B6E88)]
            : const [Color(0xFF7F9CC0), Color(0xFFC0D2E6)];
      case '50': // mist / fog
        return night
            ? const [Color(0xFF262C34), Color(0xFF4A525D)]
            : const [Color(0xFF7A8794), Color(0xFFAAB4BE)];
      default:
        return const [Color(0xFF3D7FD6), Color(0xFF8AB8EB)];
    }
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.inter().fontFamily,
      scaffoldBackgroundColor: bgPrimary,
      canvasColor: sheetBg,
      cardColor: cardBg,
      colorScheme: const ColorScheme.dark(
        primary: textPrimary,
        secondary: accentGold,
        surface: sheetBg,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: sheetBg),
      dividerColor: cardBorder,
    );
  }
}
