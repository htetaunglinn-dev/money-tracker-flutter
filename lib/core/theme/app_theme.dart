import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    return FlexThemeData.dark(
      colors: const FlexSchemeColor(
        primary: AppColors.moneyGreen,
        primaryContainer: Color(0xFF2A5C10),
        secondary: AppColors.moneyGreen,
        secondaryContainer: Color(0xFF1E3D0A),
        tertiary: Color(0xFF80CBC4),
        tertiaryContainer: Color(0xFF004D47),
        appBarColor: AppColors.moneyDark,
        error: AppColors.budgetDanger,
      ),
      scaffoldBackground: AppColors.moneyDark,
      surface: AppColors.surfaceDark,
      useMaterial3: true,
      fontFamily: 'Roboto',
    ).copyWith(
      cardColor: AppColors.cardDark,
      dividerColor: AppColors.dividerDark,
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.moneyGreen,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.dividerDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.dividerDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.moneyGreen),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.moneyGreen,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cardDark,
        selectedColor: AppColors.moneyGreen.withValues(alpha: 0.2),
        checkmarkColor: AppColors.moneyGreen,
        labelStyle: const TextStyle(color: Colors.white70),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  static ThemeData get light {
    return FlexThemeData.light(
      colors: const FlexSchemeColor(
        primary: AppColors.moneyGreen,
        primaryContainer: Color(0xFFD4F5B8),
        secondary: AppColors.moneyGreen,
        secondaryContainer: Color(0xFFE8FADC),
        tertiary: Color(0xFF006A60),
        tertiaryContainer: Color(0xFF9FF2E8),
        appBarColor: Colors.white,
        error: AppColors.budgetDanger,
      ),
      useMaterial3: true,
      fontFamily: 'Roboto',
    ).copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.moneyGreen,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
