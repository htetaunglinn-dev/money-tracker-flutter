import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/providers/shared_providers.dart';
import '../../dashboard/domain/analytics_models.dart';

part 'transactions_notifier.g.dart';

// ---------------------------------------------------------------------------
// Filter state — 'all' | 'income' | 'expense'
// ---------------------------------------------------------------------------

@riverpod
class TransactionsFilter extends _$TransactionsFilter {
  @override
  String build() => 'all';

  void select(String type) => state = type;
}

// ---------------------------------------------------------------------------
// Async list — refetches automatically when filter changes
// ---------------------------------------------------------------------------

@riverpod
Future<List<DashboardTransaction>> transactionsList(Ref ref) {
  final type = ref.watch(transactionsFilterProvider);
  return ref.read(transactionRepositoryProvider).getTransactions(type: type);
}
