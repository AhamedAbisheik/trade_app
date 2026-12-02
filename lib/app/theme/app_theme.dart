import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color background = Color(0xFF0B1220);
  static const Color surface = Color(0xFF151F30);
  static const Color primary = Color(0xFF2979FF);
  static const Color positive = Color(0xFF00C087);
  static const Color negative = Color(0xFFFF5252);
  static const Color secondaryText = Color(0xFF91A0B7);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        surface: surface,
        error: negative,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: secondaryText,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
