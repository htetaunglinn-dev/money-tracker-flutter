import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/providers/shared_providers.dart';
import '../domain/budget_models.dart';

part 'budget_notifier.g.dart';

@riverpod
Future<BudgetSummary> budgetSummary(Ref ref) {
  return ref.read(budgetRepositoryProvider).getBudgets();
}
