import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color moneyGreen = Color(0xFF5DD62C);
  static const Color moneyDark = Color(0xFF202020);
  static const Color moneyLight = Color(0xFFF8F8F8);

  // Semantic colors (match web thresholds)
  static const Color budgetSafe = Color(0xFF5DD62C);   // < 70%
  static const Color budgetWarning = Color(0xFFF59E0B); // 70–90%
  static const Color budgetDanger = Color(0xFFEF4444);  // >= 90%

  static const Color incomeColor = Color(0xFF5DD62C);
  static const Color expenseColor = Color(0xFFEF4444);

  // Surface shades
  static const Color surfaceDark = Color(0xFF2A2A2A);
  static const Color cardDark = Color(0xFF303030);
  static const Color dividerDark = Color(0xFF383838);

  /// Returns the budget-progress color based on ratio (0.0–1.0).
  static Color budgetColor(double ratio) {
    if (ratio >= 0.9) return budgetDanger;
    if (ratio >= 0.7) return budgetWarning;
    return budgetSafe;
  }
}
