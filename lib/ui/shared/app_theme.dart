import 'package:flutter/material.dart';

/// ألوان الهوية البصرية لنظام X . Lance، مستوحاة من قماش البدلة والأزرار النحاسية.
class AppColors {
  static const ink = Color(0xFF0E1016);
  static const charcoal = Color(0xFF1B1F2A);
  static const charcoalLight = Color(0xFF242A38);
  static const chalk = Color(0xFFF3EEE2);
  static const chalkDim = Color(0xFFC9C3B3);
  static const brass = Color(0xFFC6A15B);
  static const brassBright = Color(0xFFE0BC7C);
  static const brassDark = Color(0xFF8A6C37);
  static const stampRed = Color(0xFFB04A4A);
  static const stampGreen = Color(0xFF5C8A6D);
  static const amber = Color(0xFFCF9A4A);
  static const line = Color(0x1FF3EEE2);
}

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.ink,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.brass,
      secondary: AppColors.brassBright,
      surface: AppColors.charcoal,
      error: AppColors.stampRed,
    ),
    cardColor: AppColors.charcoal,
    dividerColor: AppColors.line,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.ink,
      foregroundColor: AppColors.chalk,
      elevation: 0,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: AppColors.charcoal,
      selectedIconTheme: const IconThemeData(color: AppColors.brassBright),
      unselectedIconTheme: IconThemeData(color: AppColors.chalkDim.withValues(alpha: 0.7)),
      selectedLabelTextStyle: const TextStyle(color: AppColors.brassBright, fontWeight: FontWeight.bold),
      unselectedLabelTextStyle: TextStyle(color: AppColors.chalkDim.withValues(alpha: 0.7)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brass,
        foregroundColor: AppColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.chalk,
        side: const BorderSide(color: AppColors.line),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.ink,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.brass, width: 1.4),
      ),
      labelStyle: const TextStyle(color: AppColors.chalkDim),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.chalk,
      displayColor: AppColors.chalk,
    ),
    cardTheme: CardThemeData(
      color: AppColors.charcoal,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
  );
}
