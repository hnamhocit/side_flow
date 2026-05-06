import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const navy950 = Color(0xFF070B1F);
  static const navy900 = Color(0xFF0F172A);
  static const navy800 = Color(0xFF172554);

  static const blue500 = Color(0xFF3B82F6);
  static const cyan400 = Color(0xFF22D3EE);
  static const violet500 = Color(0xFF8B5CF6);
  static const purple500 = Color(0xFFA855F7);

  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate400 = Color(0xFF94A3B8);
  static const slate700 = Color(0xFF334155);

  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
}

class AppRadii {
  static const standard = 24.0;
  static const full = 999.0;
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: AppColors.slate50,
  primaryColor: AppColors.blue500,
  colorScheme: const ColorScheme.light(
    primary: AppColors.blue500,
    secondary: AppColors.violet500,
    tertiary: AppColors.cyan400,
    surface: Colors.white,
    error: AppColors.danger,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: AppColors.navy900,
  ),
  textTheme: GoogleFonts.beVietnamProTextTheme(),
);
