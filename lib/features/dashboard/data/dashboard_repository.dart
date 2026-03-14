import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/analytics_models.dart';

const _kPocToken = 'local_poc_token';

class DashboardRepository {
  const DashboardRepository(this._client);

  final ApiClient _client;

  Future<AnalyticsData> getAnalytics(String period) async {
    final token = await _client.readToken();
    if (token == _kPocToken) return _mockAnalytics(period);

    final resp = await _client.dio.get(
      ApiEndpoints.analytics,
      queryParameters: {'period': period},
    );
    return AnalyticsData.fromJson(resp.data as Map<String, dynamic>);
  }

  // ---------------------------------------------------------------------------
  // POC mock data — mirrors realistic API responses
  // ---------------------------------------------------------------------------

  AnalyticsData _mockAnalytics(String period) {
    switch (period) {
      case AnalyticsPeriod.week:
        return _weekData();
      case AnalyticsPeriod.year:
        return _yearData();
      default:
        return _monthData();
    }
  }

  AnalyticsData _monthData() {
    final now = DateTime.now();
    return AnalyticsData(
      summary: const DashboardSummary(
        totalIncome: 3700.00,
        totalExpense: 301.39,
        balance: 3398.61,
        period: 'month',
      ),
      expensesByCategory: const [
        SpendingCategory(
          id: 'cat1',
          name: 'Food & Dining',
          icon: 'utensils',
          color: '#ef4444',
          total: 101.40,
          count: 3,
        ),
        SpendingCategory(
          id: 'cat2',
          name: 'Bills & Utilities',
          icon: 'zap',
          color: '#f59e0b',
          total: 95.00,
          count: 1,
        ),
        SpendingCategory(
          id: 'cat3',
          name: 'Entertainment',
          icon: 'film',
          color: '#a855f7',
          total: 60.99,
          count: 2,
        ),
        SpendingCategory(
          id: 'cat4',
          name: 'Healthcare',
          icon: 'heart',
          color: '#ec4899',
          total: 32.00,
          count: 1,
        ),
        SpendingCategory(
          id: 'cat5',
          name: 'Transportation',
          icon: 'car',
          color: '#3b82f6',
          total: 12.00,
          count: 1,
        ),
      ],
      recentTransactions: [
        DashboardTransaction(
          amount: 4.50,
          description: 'Morning coffee',
          type: 'expense',
          date: now.subtract(const Duration(hours: 3)),
          categoryName: 'Food & Dining',
          categoryIcon: 'coffee',
          categoryColor: '#ef4444',
        ),
        DashboardTransaction(
          amount: 12.00,
          description: 'Grab ride',
          type: 'expense',
          date: now.subtract(const Duration(days: 1)),
          categoryName: 'Transportation',
          categoryIcon: 'car',
          categoryColor: '#3b82f6',
        ),
        DashboardTransaction(
          amount: 78.40,
          description: 'Weekly groceries',
          type: 'expense',
          date: now.subtract(const Duration(days: 4)),
          categoryName: 'Food & Dining',
          categoryIcon: 'utensils',
          categoryColor: '#ef4444',
        ),
        DashboardTransaction(
          amount: 500.00,
          description: 'Freelance project',
          type: 'income',
          date: now.subtract(const Duration(days: 6)),
          categoryName: 'Freelance',
          categoryIcon: 'briefcase',
          categoryColor: '#14b8a6',
        ),
        DashboardTransaction(
          amount: 32.00,
          description: 'Pharmacy',
          type: 'expense',
          date: now.subtract(const Duration(days: 7)),
          categoryName: 'Healthcare',
          categoryIcon: 'heart',
          categoryColor: '#ec4899',
        ),
        DashboardTransaction(
          amount: 15.99,
          description: 'Netflix subscription',
          type: 'expense',
          date: now.subtract(const Duration(days: 9)),
          categoryName: 'Entertainment',
          categoryIcon: 'film',
          categoryColor: '#a855f7',
        ),
        DashboardTransaction(
          amount: 95.00,
          description: 'Electric bill',
          type: 'expense',
          date: now.subtract(const Duration(days: 11)),
          categoryName: 'Bills & Utilities',
          categoryIcon: 'zap',
          categoryColor: '#f59e0b',
        ),
        DashboardTransaction(
          amount: 3200.00,
          description: 'Monthly salary',
          type: 'income',
          date: now.subtract(const Duration(days: 13)),
          categoryName: 'Salary',
          categoryIcon: 'banknote',
          categoryColor: '#5DD62C',
        ),
      ],
    );
  }

  AnalyticsData _weekData() {
    final now = DateTime.now();
    return AnalyticsData(
      summary: const DashboardSummary(
        totalIncome: 0,
        totalExpense: 34.50,
        balance: -34.50,
        period: 'week',
      ),
      expensesByCategory: const [
        SpendingCategory(
          id: 'cat1',
          name: 'Food & Dining',
          icon: 'utensils',
          color: '#ef4444',
          total: 22.50,
          count: 2,
        ),
        SpendingCategory(
          id: 'cat5',
          name: 'Transportation',
          icon: 'car',
          color: '#3b82f6',
          total: 12.00,
          count: 1,
        ),
      ],
      recentTransactions: [
        DashboardTransaction(
          amount: 4.50,
          description: 'Morning coffee',
          type: 'expense',
          date: now.subtract(const Duration(hours: 3)),
          categoryName: 'Food & Dining',
          categoryIcon: 'coffee',
          categoryColor: '#ef4444',
        ),
        DashboardTransaction(
          amount: 12.00,
          description: 'Grab ride',
          type: 'expense',
          date: now.subtract(const Duration(days: 1)),
          categoryName: 'Transportation',
          categoryIcon: 'car',
          categoryColor: '#3b82f6',
        ),
        DashboardTransaction(
          amount: 18.00,
          description: 'Lunch with team',
          type: 'expense',
          date: now.subtract(const Duration(days: 3)),
          categoryName: 'Food & Dining',
          categoryIcon: 'utensils',
          categoryColor: '#ef4444',
        ),
      ],
    );
  }

  AnalyticsData _yearData() {
    final now = DateTime.now();
    return AnalyticsData(
      summary: const DashboardSummary(
        totalIncome: 8200.00,
        totalExpense: 2145.80,
        balance: 6054.20,
        period: 'year',
      ),
      expensesByCategory: const [
        SpendingCategory(
          id: 'cat1',
          name: 'Food & Dining',
          icon: 'utensils',
          color: '#ef4444',
          total: 820.30,
          count: 31,
        ),
        SpendingCategory(
          id: 'cat2',
          name: 'Bills & Utilities',
          icon: 'zap',
          color: '#f59e0b',
          total: 570.00,
          count: 6,
        ),
        SpendingCategory(
          id: 'cat3',
          name: 'Entertainment',
          icon: 'film',
          color: '#a855f7',
          total: 412.50,
          count: 14,
        ),
        SpendingCategory(
          id: 'cat4',
          name: 'Healthcare',
          icon: 'heart',
          color: '#ec4899',
          total: 213.00,
          count: 7,
        ),
        SpendingCategory(
          id: 'cat5',
          name: 'Transportation',
          icon: 'car',
          color: '#3b82f6',
          total: 130.00,
          count: 11,
        ),
      ],
      recentTransactions: [
        DashboardTransaction(
          amount: 4.50,
          description: 'Morning coffee',
          type: 'expense',
          date: now.subtract(const Duration(hours: 3)),
          categoryName: 'Food & Dining',
          categoryIcon: 'coffee',
          categoryColor: '#ef4444',
        ),
        DashboardTransaction(
          amount: 12.00,
          description: 'Grab ride',
          type: 'expense',
          date: now.subtract(const Duration(days: 1)),
          categoryName: 'Transportation',
          categoryIcon: 'car',
          categoryColor: '#3b82f6',
        ),
        DashboardTransaction(
          amount: 78.40,
          description: 'Weekly groceries',
          type: 'expense',
          date: now.subtract(const Duration(days: 4)),
          categoryName: 'Food & Dining',
          categoryIcon: 'utensils',
          categoryColor: '#ef4444',
        ),
        DashboardTransaction(
          amount: 500.00,
          description: 'Freelance project',
          type: 'income',
          date: now.subtract(const Duration(days: 6)),
          categoryName: 'Freelance',
          categoryIcon: 'briefcase',
          categoryColor: '#14b8a6',
        ),
        DashboardTransaction(
          amount: 95.00,
          description: 'Electric bill',
          type: 'expense',
          date: now.subtract(const Duration(days: 11)),
          categoryName: 'Bills & Utilities',
          categoryIcon: 'zap',
          categoryColor: '#f59e0b',
        ),
      ],
    );
  }
}
