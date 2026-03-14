import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/budget_models.dart';

const _kPocToken = 'local_poc_token';

class BudgetRepository {
  const BudgetRepository(this._client);

  final ApiClient _client;

  Future<BudgetSummary> getBudgets({String period = 'month'}) async {
    final token = await _client.readToken();
    if (token == _kPocToken) return _mockBudgets();

    final resp = await _client.dio.get(
      ApiEndpoints.budgets,
      queryParameters: {'period': period},
    );
    final list = (resp.data['budgets'] as List).cast<Map<String, dynamic>>();
    final budgets = list.map(Budget.fromJson).toList();
    final double totalBudget = (resp.data['totalBudget'] as num?)?.toDouble() ??
        budgets.fold<double>(0.0, (sum, b) => sum + b.limit);
    final double totalSpent = (resp.data['totalSpent'] as num?)?.toDouble() ??
        budgets.fold<double>(0.0, (sum, b) => sum + b.spent);
    return BudgetSummary(
      totalBudget: totalBudget,
      totalSpent: totalSpent,
      budgets: budgets,
    );
  }

  // ---------------------------------------------------------------------------
  // POC mock data — 6 realistic monthly budgets
  // ---------------------------------------------------------------------------

  BudgetSummary _mockBudgets() {
    final budgets = [
      const Budget(
        id: 'b1',
        categoryId: 'cat_food',
        categoryName: 'Food & Dining',
        categoryIcon: 'utensils',
        categoryColor: '#ef4444',
        limit: 300.00,
        spent: 101.40,
        period: 'month',
      ),
      const Budget(
        id: 'b2',
        categoryId: 'cat_bills',
        categoryName: 'Bills & Utilities',
        categoryIcon: 'receipt',
        categoryColor: '#f59e0b',
        limit: 100.00,
        spent: 95.00,
        period: 'month',
      ),
      const Budget(
        id: 'b3',
        categoryId: 'cat_entertainment',
        categoryName: 'Entertainment',
        categoryIcon: 'film',
        categoryColor: '#8b5cf6',
        limit: 50.00,
        spent: 76.99,
        period: 'month',
      ),
      const Budget(
        id: 'b4',
        categoryId: 'cat_health',
        categoryName: 'Health',
        categoryIcon: 'heart',
        categoryColor: '#ec4899',
        limit: 80.00,
        spent: 77.00,
        period: 'month',
      ),
      const Budget(
        id: 'b5',
        categoryId: 'cat_transport',
        categoryName: 'Transport',
        categoryIcon: 'car',
        categoryColor: '#3b82f6',
        limit: 60.00,
        spent: 20.50,
        period: 'month',
      ),
      const Budget(
        id: 'b6',
        categoryId: 'cat_shopping',
        categoryName: 'Shopping',
        categoryIcon: 'shopping-bag',
        categoryColor: '#a855f7',
        limit: 150.00,
        spent: 44.99,
        period: 'month',
      ),
    ];

    final totalBudget = budgets.fold(0.0, (sum, b) => sum + b.limit);
    final totalSpent = budgets.fold(0.0, (sum, b) => sum + b.spent);
    return BudgetSummary(
      totalBudget: totalBudget,
      totalSpent: totalSpent,
      budgets: budgets,
    );
  }
}
