/// Domain models for the dashboard analytics feature.
/// Mirrors the shape of GET /api/analytics on the backend.
library;

class AnalyticsPeriod {
  AnalyticsPeriod._();
  static const String week = 'week';
  static const String month = 'month';
  static const String year = 'year';
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.period,
  });

  final double totalIncome;
  final double totalExpense;
  final double balance;
  final String period;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      DashboardSummary(
        totalIncome: (json['totalIncome'] as num).toDouble(),
        totalExpense: (json['totalExpense'] as num).toDouble(),
        balance: (json['balance'] as num).toDouble(),
        period: json['period'] as String,
      );
}

class SpendingCategory {
  const SpendingCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.total,
    required this.count,
  });

  final String id;
  final String name;
  final String icon;
  final String color;
  final double total;
  final int count;

  factory SpendingCategory.fromJson(Map<String, dynamic> json) =>
      SpendingCategory(
        id: (json['_id'] ?? json['id'] ?? '') as String,
        name: json['name'] as String,
        icon: json['icon'] as String,
        color: json['color'] as String,
        total: (json['total'] as num).toDouble(),
        count: (json['count'] as num).toInt(),
      );
}

class DashboardTransaction {
  const DashboardTransaction({
    required this.amount,
    required this.description,
    required this.type,
    required this.date,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
  });

  final double amount;
  final String description;
  final String type; // 'income' | 'expense'
  final DateTime date;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;

  bool get isExpense => type == 'expense';

  factory DashboardTransaction.fromJson(Map<String, dynamic> json) {
    final cat = json['category'] as Map<String, dynamic>? ?? {};
    return DashboardTransaction(
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      type: json['type'] as String,
      date: DateTime.parse(json['date'] as String).toLocal(),
      categoryName: cat['name'] as String? ?? '',
      categoryIcon: cat['icon'] as String? ?? '',
      categoryColor: cat['color'] as String? ?? '#888888',
    );
  }
}

class AnalyticsData {
  const AnalyticsData({
    required this.summary,
    required this.expensesByCategory,
    required this.recentTransactions,
  });

  final DashboardSummary summary;
  final List<SpendingCategory> expensesByCategory;
  final List<DashboardTransaction> recentTransactions;

  factory AnalyticsData.fromJson(Map<String, dynamic> json) => AnalyticsData(
        summary: DashboardSummary.fromJson(
            json['summary'] as Map<String, dynamic>),
        expensesByCategory: (json['expensesByCategory'] as List<dynamic>)
            .map((e) =>
                SpendingCategory.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentTransactions: (json['recentTransactions'] as List<dynamic>)
            .map((e) =>
                DashboardTransaction.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
