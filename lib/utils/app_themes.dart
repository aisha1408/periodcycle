import 'package:flutter/material.dart';

/// Application color constants with soft, feminine palette
class AppColors {
  // Primary rose colors
  static const Color primaryRose = Color(0xFFC2185B);
  static const Color primaryRoseLight = Color(0xFFE91E63);
  static const Color primaryRoseDark = Color(0xFF880E4F);

  // Lavender palette
  static const Color lavender = Color(0xFFB39DDB);
  static const Color lavenderLight = Color(0xFFE1BEE7);
  static const Color lavenderDark = Color(0xFF7E57C2);

  // Soft pink
  static const Color softPink = Color(0xFFF8BBD0);
  static const Color softPinkDark = Color(0xFFF48FB1);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color mediumGray = Color(0xFFBDBDBD);
  static const Color darkGray = Color(0xFF424242);

  // Status colors
  static const Color periodRed = Color(0xFFD32F2F);
  static const Color fertileOrange = Color(0xFFFFA726);
  static const Color ovulationYellow = Color(0xFFFFEB3B);
  static const Color safeGreen = Color(0xFF66BB6A);

  // Dark mode neutrals
  static const Color darkModeBg = Color(0xFF121212);
  static const Color darkModeCard = Color(0xFF1E1E1E);
  static const Color darkModeText = Color(0xFFE0E0E0);
}

/// Light theme data
class AppThemes {
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: AppColors.primaryRose,
        onPrimary: AppColors.white,
        secondary: AppColors.lavender,
        onSecondary: AppColors.white,
        surface: AppColors.white,
        error: AppColors.periodRed,
      ),
      scaffoldBackgroundColor: AppColors.lightGray,
      cardColor: AppColors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryRose,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.darkGray,
          fontWeight: FontWeight.bold,
          fontSize: 28,
        ),
        headlineMedium: TextStyle(
          color: AppColors.darkGray,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        titleLarge: TextStyle(
          color: AppColors.darkGray,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        bodyLarge: TextStyle(
          color: AppColors.darkGray,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: AppColors.mediumGray,
          fontSize: 14,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryRose,
        foregroundColor: AppColors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRose,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.primaryRose),
          foregroundColor: AppColors.primaryRose,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.softPink.withOpacity(0.1),
        labelStyle: const TextStyle(color: AppColors.darkGray),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primaryRoseLight,
        onPrimary: AppColors.darkModeBg,
        secondary: AppColors.lavender,
        onSecondary: AppColors.darkModeBg,
        surface: AppColors.darkModeCard,
        error: AppColors.periodRed,
      ),
      scaffoldBackgroundColor: AppColors.darkModeBg,
      cardColor: AppColors.darkModeCard,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkModeCard,
        foregroundColor: AppColors.darkModeText,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.darkModeText,
          fontWeight: FontWeight.bold,
          fontSize: 28,
        ),
        headlineMedium: TextStyle(
          color: AppColors.darkModeText,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        titleLarge: TextStyle(
          color: AppColors.darkModeText,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        bodyLarge: TextStyle(
          color: AppColors.darkModeText,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: Color(0xFFB0B0B0),
          fontSize: 14,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryRoseLight,
        foregroundColor: AppColors.darkModeBg,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRoseLight,
          foregroundColor: AppColors.darkModeBg,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.primaryRoseLight),
          foregroundColor: AppColors.primaryRoseLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkModeCard,
        labelStyle: const TextStyle(color: AppColors.darkModeText),
        side: const BorderSide(color: AppColors.lavender),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

/// Missing add this constant
const Color softPinkLight = Color(0xFFF5C2D3);
