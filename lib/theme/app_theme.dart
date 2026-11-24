import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const navy = Color(0xFF0E1B33);
  static const navyDeep = Color(0xFF0A1526);
  static const gold = Color(0xFFF5A623);
  static const goldDark = Color(0xFFE0951A);
  static const canvas = Color(0xFFF7F8FA);
  static const charcoal = Color(0xFF1E2430);
  static const grey = Color(0xFF8A93A3);
  static const border = Color(0xFFE7E9EE);
  static const green = Color(0xFF2FA66A);
  static const rust = Color(0xFFD9534F);
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        primary: AppColors.navy,
        secondary: AppColors.gold,
        surface: AppColors.canvas,
      ),
      textTheme: GoogleFonts.interTextTheme(),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.navy,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      useMaterial3: true,
    );
  }
}
