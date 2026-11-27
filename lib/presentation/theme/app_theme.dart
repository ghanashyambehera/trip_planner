import 'package:flutter/material.dart';

class AppColors {
  static const cyan = Color(0xFF00A0C8);
  static const navy = Color(0xFF12344D);
  static const cream = Color(0xFFF4F7FA);
}

ThemeData buildAppTheme() {
  const seed = AppColors.cyan;
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    primary: seed,
    surface: Colors.white,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.cyan,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
      ),
    ),
  );
}
