import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/providers/shared_providers.dart';
import '../domain/transaction_models.dart';

part 'quick_add_notifier.g.dart';

// ---------------------------------------------------------------------------
// Categories — cached per type
// ---------------------------------------------------------------------------

@riverpod
Future<List<TransactionCategory>> transactionCategories(
  Ref ref,
  String type,
) {
  return ref.read(transactionRepositoryProvider).getCategories(type);
}

// ---------------------------------------------------------------------------
// QuickAdd form state
// ---------------------------------------------------------------------------

class QuickAddState {
  const QuickAddState({
    this.type = 'expense',
    this.amount = '',
    this.description = '',
    this.selectedCategory,
    this.date,
    this.isSubmitting = false,
    this.error,
    this.submitted = false,
  });

  final String type;
  final String amount;
  final String description;
  final TransactionCategory? selectedCategory;
  final DateTime? date;
  final bool isSubmitting;
  final String? error;
  final bool submitted;

  QuickAddState copyWith({
    String? type,
    String? amount,
    String? description,
    TransactionCategory? selectedCategory,
    bool clearCategory = false,
    DateTime? date,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
    bool? submitted,
  }) {
    return QuickAddState(
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      date: date ?? this.date,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : (error ?? this.error),
      submitted: submitted ?? this.submitted,
    );
  }

  bool get isValid =>
      amount.isNotEmpty &&
      double.tryParse(amount) != null &&
      double.parse(amount) > 0 &&
      description.trim().isNotEmpty &&
      selectedCategory != null;
}

@riverpod
class QuickAddNotifier extends _$QuickAddNotifier {
  @override
  QuickAddState build() => const QuickAddState();

  void setType(String type) {
    state = state.copyWith(type: type, clearCategory: true);
  }

  void setAmount(String amount) {
    state = state.copyWith(amount: amount, clearError: true);
  }

  void setDescription(String description) {
    state = state.copyWith(description: description, clearError: true);
  }

  void selectCategory(TransactionCategory cat) {
    state = state.copyWith(selectedCategory: cat);
  }

  void setDate(DateTime date) {
    state = state.copyWith(date: date);
  }

  Future<void> submit() async {
    if (!state.isValid || state.isSubmitting) return;

    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final req = TransactionRequest(
        amount: double.parse(state.amount),
        description: state.description.trim(),
        type: state.type,
        categoryId: state.selectedCategory!.id,
        date: state.date ?? DateTime.now(),
      );
      await ref.read(transactionRepositoryProvider).createTransaction(req);
      state = state.copyWith(isSubmitting: false, submitted: true);
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: e.toString(),
      );
    }
  }
}
