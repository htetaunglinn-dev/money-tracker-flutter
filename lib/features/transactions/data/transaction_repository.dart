import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../dashboard/domain/analytics_models.dart';
import '../domain/transaction_models.dart';

const _kPocToken = 'local_poc_token';

/// POC mock categories — mirrors what the web app seeds in MongoDB.
const _kMockExpenseCategories = [
  {'_id': 'cat_food', 'name': 'Food & Dining', 'icon': 'utensils', 'color': '#f97316', 'type': 'expense'},
  {'_id': 'cat_transport', 'name': 'Transport', 'icon': 'car', 'color': '#3b82f6', 'type': 'expense'},
  {'_id': 'cat_shopping', 'name': 'Shopping', 'icon': 'shopping-bag', 'color': '#a855f7', 'type': 'expense'},
  {'_id': 'cat_bills', 'name': 'Bills & Utilities', 'icon': 'receipt', 'color': '#ef4444', 'type': 'expense'},
  {'_id': 'cat_health', 'name': 'Health', 'icon': 'heart', 'color': '#ec4899', 'type': 'expense'},
  {'_id': 'cat_entertainment', 'name': 'Entertainment', 'icon': 'film', 'color': '#8b5cf6', 'type': 'expense'},
  {'_id': 'cat_coffee', 'name': 'Coffee', 'icon': 'coffee', 'color': '#a16207', 'type': 'expense'},
  {'_id': 'cat_other_exp', 'name': 'Other', 'icon': 'more-horizontal', 'color': '#6b7280', 'type': 'expense'},
];

const _kMockIncomeCategories = [
  {'_id': 'cat_salary', 'name': 'Salary', 'icon': 'briefcase', 'color': '#5DD62C', 'type': 'income'},
  {'_id': 'cat_freelance', 'name': 'Freelance', 'icon': 'trending-up', 'color': '#22c55e', 'type': 'income'},
  {'_id': 'cat_gift', 'name': 'Gift', 'icon': 'gift', 'color': '#f43f5e', 'type': 'income'},
  {'_id': 'cat_investment', 'name': 'Investment', 'icon': 'coins', 'color': '#f59e0b', 'type': 'income'},
  {'_id': 'cat_other_inc', 'name': 'Other', 'icon': 'more-horizontal', 'color': '#6b7280', 'type': 'income'},
];

class TransactionRepository {
  const TransactionRepository(this._client);

  final ApiClient _client;

  Future<List<TransactionCategory>> getCategories(String type) async {
    final token = await _client.readToken();
    if (token == _kPocToken) {
      final raw = type == 'income' ? _kMockIncomeCategories : _kMockExpenseCategories;
      return raw.map((m) => TransactionCategory.fromJson(Map<String, dynamic>.from(m))).toList();
    }

    final resp = await _client.dio.get(
      ApiEndpoints.categories,
      queryParameters: {'type': type},
    );
    final list = (resp.data['categories'] as List).cast<Map<String, dynamic>>();
    return list.map(TransactionCategory.fromJson).toList();
  }

  Future<void> createTransaction(TransactionRequest req) async {
    final token = await _client.readToken();
    if (token == _kPocToken) return; // no-op in POC

    await _client.dio.post(
      ApiEndpoints.transactions,
      data: req.toJson(),
    );
  }

  Future<List<DashboardTransaction>> getTransactions({String? type}) async {
    final token = await _client.readToken();
    if (token == _kPocToken) {
      final all = _mockTransactions();
      if (type == null || type == 'all') return all;
      return all.where((tx) => tx.type == type).toList();
    }

    final resp = await _client.dio.get(
      ApiEndpoints.transactions,
      queryParameters: {
        if (type != null && type != 'all') 'type': type,
      },
    );
    final list = (resp.data['transactions'] as List).cast<Map<String, dynamic>>();
    return list.map(DashboardTransaction.fromJson).toList();
  }

  // ---------------------------------------------------------------------------
  // POC mock data — 15 realistic transactions, newest first
  // ---------------------------------------------------------------------------

  List<DashboardTransaction> _mockTransactions() {
    final now = DateTime.now();
    return [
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
        categoryName: 'Transport',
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
        categoryIcon: 'trending-up',
        categoryColor: '#22c55e',
      ),
      DashboardTransaction(
        amount: 32.00,
        description: 'Pharmacy',
        type: 'expense',
        date: now.subtract(const Duration(days: 7)),
        categoryName: 'Health',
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
        categoryColor: '#8b5cf6',
      ),
      DashboardTransaction(
        amount: 95.00,
        description: 'Electric bill',
        type: 'expense',
        date: now.subtract(const Duration(days: 11)),
        categoryName: 'Bills & Utilities',
        categoryIcon: 'receipt',
        categoryColor: '#ef4444',
      ),
      DashboardTransaction(
        amount: 3200.00,
        description: 'Monthly salary',
        type: 'income',
        date: now.subtract(const Duration(days: 13)),
        categoryName: 'Salary',
        categoryIcon: 'briefcase',
        categoryColor: '#5DD62C',
      ),
      DashboardTransaction(
        amount: 44.99,
        description: 'New headphones',
        type: 'expense',
        date: now.subtract(const Duration(days: 15)),
        categoryName: 'Shopping',
        categoryIcon: 'shopping-bag',
        categoryColor: '#a855f7',
      ),
      DashboardTransaction(
        amount: 18.00,
        description: 'Lunch with team',
        type: 'expense',
        date: now.subtract(const Duration(days: 17)),
        categoryName: 'Food & Dining',
        categoryIcon: 'utensils',
        categoryColor: '#ef4444',
      ),
      DashboardTransaction(
        amount: 200.00,
        description: 'Birthday gift',
        type: 'income',
        date: now.subtract(const Duration(days: 18)),
        categoryName: 'Gift',
        categoryIcon: 'gift',
        categoryColor: '#f43f5e',
      ),
      DashboardTransaction(
        amount: 45.00,
        description: 'Gym membership',
        type: 'expense',
        date: now.subtract(const Duration(days: 20)),
        categoryName: 'Health',
        categoryIcon: 'heart',
        categoryColor: '#ec4899',
      ),
      DashboardTransaction(
        amount: 8.50,
        description: 'Parking fee',
        type: 'expense',
        date: now.subtract(const Duration(days: 22)),
        categoryName: 'Transport',
        categoryIcon: 'car',
        categoryColor: '#3b82f6',
      ),
      DashboardTransaction(
        amount: 60.99,
        description: 'Concert tickets',
        type: 'expense',
        date: now.subtract(const Duration(days: 25)),
        categoryName: 'Entertainment',
        categoryIcon: 'film',
        categoryColor: '#8b5cf6',
      ),
      DashboardTransaction(
        amount: 750.00,
        description: 'Stock dividend',
        type: 'income',
        date: now.subtract(const Duration(days: 28)),
        categoryName: 'Investment',
        categoryIcon: 'coins',
        categoryColor: '#f59e0b',
      ),
    ];
  }
}
