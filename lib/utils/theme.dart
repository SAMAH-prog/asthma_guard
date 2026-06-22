import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF1E6F7A);
  static const Color secondaryColor = Color(0xFF0F3650);
  static const Color accentColor = Color(0xFF82D8C9);
  static const Color successColor = Color(0xFF39B27A);
  static const Color warningColor = Color(0xFFF5A623);
  static const Color errorColor = Color(0xFFE05B5B);
  static const Color surfaceColor = Color(0xFFF7FAFC);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color textColor = Color(0xFF10253F);
  static const Color mutedTextColor = Color(0xFF66758F);
  static const Color borderColor = Color(0xFFE8EEF5);

  static ThemeData _baseTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final baseColor = isDark
        ? const Color(0xFF0E1627)
        : const Color(0xFFF7FAFC);
    final cardColor = isDark ? const Color(0xFF132238) : Colors.white;
    final text = isDark ? Colors.white : textColor;
    final muted = isDark ? const Color(0xFF9AA8C1) : mutedTextColor;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: baseColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: brightness,
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: accentColor,
        surface: baseColor,
        error: errorColor,
      ),
      textTheme: GoogleFonts.manropeTextTheme().copyWith(
        displayLarge: GoogleFonts.manrope(
          color: text,
          fontSize: 32,
          fontWeight: FontWeight.w800,
        ),
        displayMedium: GoogleFonts.manrope(
          color: text,
          fontSize: 26,
          fontWeight: FontWeight.w700,
        ),
        displaySmall: GoogleFonts.manrope(
          color: text,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: GoogleFonts.manrope(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: GoogleFonts.manrope(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: GoogleFonts.manrope(
          color: text,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: GoogleFonts.manrope(color: text, fontSize: 16),
        bodyMedium: GoogleFonts.manrope(color: text, fontSize: 14),
        bodySmall: GoogleFonts.manrope(color: muted, fontSize: 12),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: baseColor,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: borderColor),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF0F1B32) : const Color(0xFFF9FBFD),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: errorColor),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      dividerTheme: const DividerThemeData(color: borderColor, thickness: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF0D1527) : Colors.white,
        indicatorColor: primaryColor.withValues(alpha: 0.1),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF0D1527) : Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  static final ThemeData lightTheme = _baseTheme(Brightness.light);
  static final ThemeData darkTheme = _baseTheme(Brightness.dark);
}
