import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color catOrange = Color(0xFFFF8C42);
  static const Color catPurple = Color(0xFF9B5DE5);
  static const Color catPink = Color(0xFFFF6B9D);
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

  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: isDark ? darkBg : lightBg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: catOrange,
        onPrimary: Colors.white,
        secondary: catPurple,
        onSecondary: Colors.white,
        tertiary: catPink,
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
          borderSide: const BorderSide(color: catOrange, width: 2),
        ),
        hintStyle: TextStyle(
            color: isDark ? Colors.white38 : Colors.black38),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}