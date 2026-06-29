import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1E1B2E);
  static const Color accent = Color(0xFFE3A547);
  static const Color lightBg = Color(0xFFFAF8F5);
  static const Color darkBg = Color(0xFF121118);
  static const Color success = Color(0xFF3DA35D);
  static const Color error = Color(0xFFE15554);
  static const Color star = Color(0xFFE3A547);
}

final lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.lightBg,
  primaryColor: AppColors.primary,
  colorScheme: const ColorScheme.light(primary: AppColors.primary, secondary: AppColors.accent),
  appBarTheme: const AppBarTheme(backgroundColor: AppColors.lightBg, elevation: 0),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
);

final darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.darkBg,
  primaryColor: AppColors.primary,
  colorScheme: const ColorScheme.dark(primary: AppColors.primary, secondary: AppColors.accent),
  appBarTheme: const AppBarTheme(backgroundColor: AppColors.darkBg, elevation: 0),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
);
