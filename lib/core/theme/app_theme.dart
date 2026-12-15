import 'package:flutter/material.dart';

class YouMateColors {
  YouMateColors._();
  static const background = Color(0xFFFFF5F8);
  static const primary = Color(0xFFD81B60);
  static const primaryDark = Color(0xFFAD1457);
  static const navy = Color(0xFF1E1B4B);
  static const ink = Color(0xFF1B1730);
  static const muted = Color(0xFF5E5870);
  static const border = Color(0xFFEBD9E1);
  static const blush = Color(0xFFFCE4EC);
  static const green = Color(0xFF1D6B4F);
  static const greenSoft = Color(0xFFDFF3EA);
  static const lavender = Color(0xFFDAD7F7);
  static const orange = Color(0xFFFF9A5C);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: YouMateColors.primary,
      brightness: Brightness.light,
      primary: YouMateColors.primary,
      secondary: YouMateColors.navy,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: YouMateColors.background,
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: YouMateColors.background,
        foregroundColor: YouMateColors.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: YouMateColors.ink,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 30, height: 1.1, fontWeight: FontWeight.w800, color: YouMateColors.ink, letterSpacing: -0.8),
        headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: YouMateColors.ink, letterSpacing: -0.5),
        titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: YouMateColors.ink),
        titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: YouMateColors.ink),
        bodyLarge: TextStyle(fontSize: 15, color: YouMateColors.ink),
        bodyMedium: TextStyle(fontSize: 14, color: YouMateColors.ink),
        bodySmall: TextStyle(fontSize: 12, color: YouMateColors.muted),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: YouMateColors.muted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: YouMateColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: YouMateColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: YouMateColors.primary, width: 1.4)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: YouMateColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: YouMateColors.navy,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: YouMateColors.navy, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      dividerColor: YouMateColors.border,
    );
  }
}
