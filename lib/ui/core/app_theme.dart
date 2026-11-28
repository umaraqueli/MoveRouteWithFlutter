import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const midnight = Color(0xFF0B1326);
  static const primary = Color(0xFF84CC16);
  static const cyan = Color(0xFF06B6D4);
  static const orange = Color(0xFFF97316);

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: midnight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.dark,
        surface: midnight,
        primary: primary,
        secondary: cyan,
        tertiary: orange,
      ),
      useMaterial3: true,
      fontFamily: 'Lexend',
      textTheme: Typography.whiteMountainView.apply(
        fontFamily: 'Lexend',
        displayColor: const Color(0xFFDAE2FD),
        bodyColor: const Color(0xFFDAE2FD),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: midnight,
        indicatorColor: primary.withOpacity(0.18),
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
