import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFFF6F5F0);
  static const Color surface = Colors.white;
  static const Color primaryYellow = Color(0xFFF5B800);
  static const Color darkCharcoal = Color(0xFF1E1E1E);
  static const Color textSecondary = Color(0xFF757575);
  static const Color borderLight = Color(0xFFE0DFD9);
  static const Color dangerRed = Color(0xFFD32F2F);
  static const Color dangerBg = Color(0xFFFDECEA);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryYellow,
        primary: primaryYellow,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: darkCharcoal),
        titleTextStyle: TextStyle(
          color: darkCharcoal,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}