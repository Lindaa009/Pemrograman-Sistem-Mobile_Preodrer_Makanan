import 'package:flutter/material.dart';

abstract class AppTheme {
  static const primary = Color(0xFF0F766E);
  static const background = Color(0xFFFFFFFF);
  static const heading = Color(0xFF172B4D);
  static const bodyText = Color(0xFF475569);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      surface: background,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: heading,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: heading,
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: heading,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: heading,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: heading,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: bodyText,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: bodyText,
      ),
    ),
    inputDecorationTheme: OutlineInputBorderTheme.value,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}

abstract class OutlineInputBorderTheme {
  static const value = InputDecorationTheme(
    border: OutlineInputBorder(),
  );
}
