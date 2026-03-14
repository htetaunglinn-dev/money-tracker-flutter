import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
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
}
