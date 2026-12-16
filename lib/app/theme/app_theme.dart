import 'package:flutter/material.dart';

abstract class AppTheme {
  static const primary = Color(0xFFC8361A);
  static const background = Color(0xFFF6F6F8);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: primary, primary: primary),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: OutlineInputBorderTheme.value,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: primary,
      ),
    ),
  );
}

abstract class OutlineInputBorderTheme {
  static const value = InputDecorationTheme(border: OutlineInputBorder());
}
