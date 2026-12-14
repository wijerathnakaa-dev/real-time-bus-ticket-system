import 'package:flutter/material.dart';

/// Colour tokens from the Figma variable collection "CityBus Go Tokens".
class AppColors {
  static const primary = Color(0xFF2453E6);
  static const primarySoft = Color(0xFFE8EEFD);
  static const navy = Color(0xFF0B1A3A);
  static const navy2 = Color(0xFF1B2B4F);
  static const accent = Color(0xFFFFC43D);
  static const accentSoft = Color(0xFFFFF4DA);

  static const background = Color(0xFFF3F5FA);
  static const card = Colors.white;
  static const border = Color(0xFFE1E6EF);

  static const text = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF4A5568);
  static const textMuted = Color(0xFF8A94A6);

  static const success = Color(0xFF16A34A);
  static const successText = Color(0xFF15803D);
  static const successSoft = Color(0xFFE3F6EA);
  static const warning = Color(0xFFF59E0B);
  static const warningText = Color(0xFF8A5A00);
  static const warningSoft = Color(0xFFFEF3D9);
  static const danger = Color(0xFFDC2626);
  static const dangerText = Color(0xFFB91C1C);
  static const dangerSoft = Color(0xFFFDE7E7);
  static const occupied = Color(0xFF3B4A63);

  static const mapLand = Color(0xFFEEF1F6);
  static const mapRoad = Colors.white;
  static const mapWater = Color(0xFFCFE3F7);
  static const mapPark = Color(0xFFDDF0DC);
}

/// Text styles from the Figma text styles (Plus Jakarta Sans).
class T {
  static const _f = 'PlusJakartaSans';
  static const display = TextStyle(fontFamily: _f, fontSize: 32, height: 38 / 32, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.6);
  static const h1 = TextStyle(fontFamily: _f, fontSize: 24, height: 30 / 24, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.3);
  static const h2 = TextStyle(fontFamily: _f, fontSize: 20, height: 26 / 20, fontWeight: FontWeight.w700, color: AppColors.text);
  static const h3 = TextStyle(fontFamily: _f, fontSize: 17, height: 22 / 17, fontWeight: FontWeight.w700, color: AppColors.text);
  static const body = TextStyle(fontFamily: _f, fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w400, color: AppColors.text);
  static const bodyStrong = TextStyle(fontFamily: _f, fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w600, color: AppColors.text);
  static const label = TextStyle(fontFamily: _f, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary);
  static const labelStrong = TextStyle(fontFamily: _f, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w700, color: AppColors.text);
  static const caption = TextStyle(fontFamily: _f, fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w400, color: AppColors.textMuted);
  static const overline = TextStyle(fontFamily: _f, fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8);
  static const number = TextStyle(fontFamily: _f, fontSize: 40, height: 44 / 40, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -1);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'PlusJakartaSans',
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, primary: AppColors.primary, surface: Colors.white),
    scaffoldBackgroundColor: AppColors.background,
  );
  return base.copyWith(
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.navy,
      contentTextStyle: T.label.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
    dividerColor: AppColors.border,
  );
}
