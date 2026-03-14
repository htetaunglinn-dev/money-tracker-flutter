/// Domain models for the budget feature.
/// Mirrors the shape of GET /api/budgets on the backend.
library;

class Budget {
  const Budget({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.limit,
    required this.spent,
    required this.period,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;
  final double limit;
  final double spent;
  final String period; // 'month'

  double get ratio => limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
  double get remaining => limit - spent;
  bool get isOverBudget => spent > limit;

  factory Budget.fromJson(Map<String, dynamic> json) {
    final cat = json['category'] as Map<String, dynamic>? ?? {};
    return Budget(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      categoryId: cat['_id'] as String? ?? '',
      categoryName: cat['name'] as String? ?? '',
      categoryIcon: cat['icon'] as String? ?? '',
      categoryColor: cat['color'] as String? ?? '#888888',
      limit: (json['limit'] as num).toDouble(),
      spent: (json['spent'] as num? ?? 0).toDouble(),
      period: json['period'] as String? ?? 'month',
    );
  }
}

class BudgetSummary {
  const BudgetSummary({
    required this.totalBudget,
    required this.totalSpent,
    required this.budgets,
  });

  final double totalBudget;
  final double totalSpent;
  final List<Budget> budgets;

  double get totalRemaining => totalBudget - totalSpent;
  double get overallRatio => totalBudget > 0 ? (totalSpent / totalBudget).clamp(0.0, 1.0) : 0.0;
}
