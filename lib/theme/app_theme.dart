import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/app_settings.dart';

class AppTheme {
  static const Color priorityHigh = Color(0xFFFF6B9D);
  static const Color priorityMedium = Color(0xFFFF8C42);
  static const Color priorityLow = Color(0xFF4CAF50);

  static const Color darkBg = Color(0xFF0F0F14);
  static const Color darkSurface = Color(0xFF1A1A24);
  static const Color darkCard = Color(0xFF22222F);
  static const Color darkBorder = Color(0xFF2E2E3E);

  static const Color lightBg = Color(0xFFFAF8F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF5F3F0);
  static const Color lightBorder = Color(0xFFE8E4E0);

  static Color get catOrange => AppPalettes.whisker.primary;
  static Color get catPurple => AppPalettes.whisker.secondary;
  static Color get catPink => AppPalettes.whisker.accent;

  static ThemeData buildTheme(Brightness brightness, AppPalette palette) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: isDark ? darkBg : lightBg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.primary,
        onPrimary: Colors.white,
        secondary: palette.secondary,
        onSecondary: Colors.white,
        tertiary: palette.accent,
        onTertiary: Colors.white,
        error: Colors.redAccent,
        onError: Colors.white,
        surface: isDark ? darkSurface : lightSurface,
        onSurface: isDark ? Colors.white : const Color(0xFF1A1A2E),
        surfaceContainerHighest: isDark ? darkCard : lightCard,
        onSurfaceVariant: isDark ? Colors.white70 : Colors.black54,
      ),
      textTheme: GoogleFonts.dmSansTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? darkBg : lightBg,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: isDark ? darkCard : lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
              color: isDark ? darkBorder : lightBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkCard : lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? darkBorder : lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? darkBorder : lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.primary, width: 2),
        ),
        hintStyle:
        TextStyle(color: isDark ? Colors.white38 : Colors.black38),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.primary,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: const StadiumBorder(),
      ),
    );
  }

  static ThemeData get darkTheme =>
      buildTheme(Brightness.dark, AppPalettes.whisker);
  static ThemeData get lightTheme =>
      buildTheme(Brightness.light, AppPalettes.whisker);
}