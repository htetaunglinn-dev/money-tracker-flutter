import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/api_client.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/budget/data/budget_repository.dart';
import '../../features/dashboard/data/dashboard_repository.dart';
import '../../features/wallets/data/wallet_repository.dart';
import '../../features/transactions/data/transaction_repository.dart';

part 'shared_providers.g.dart';

// ---------------------------------------------------------------------------
// ApiClient — singleton
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) => ApiClient();

// ---------------------------------------------------------------------------
// SharedPreferences — async singleton, initialized in main.dart
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  // Overridden in main() via ProviderScope overrides after await.
  throw UnimplementedError('SharedPreferences not yet initialized');
}

// ---------------------------------------------------------------------------
// AuthRepository
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepository(ref.read(apiClientProvider), ref.read(sharedPreferencesProvider));
}

// ---------------------------------------------------------------------------
// DashboardRepository
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
DashboardRepository dashboardRepository(Ref ref) {
  return DashboardRepository(ref.read(apiClientProvider));
}

// ---------------------------------------------------------------------------
// TransactionRepository
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
TransactionRepository transactionRepository(Ref ref) {
  return TransactionRepository(ref.read(apiClientProvider));
}

// ---------------------------------------------------------------------------
// BudgetRepository
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
BudgetRepository budgetRepository(Ref ref) {
  return BudgetRepository(ref.read(apiClientProvider));
}

// ---------------------------------------------------------------------------
// WalletRepository
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
WalletRepository walletRepository(Ref ref) {
  return WalletRepository(ref.read(apiClientProvider));
}
