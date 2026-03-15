import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/wallet_models.dart';

const _kPocToken = 'local_poc_token';

class WalletRepository {
  const WalletRepository(this._client);

  final ApiClient _client;

  Future<WalletSummary> getWallets() async {
    final token = await _client.readToken();
    if (token == _kPocToken) return _mockWallets();

    final resp = await _client.dio.get(ApiEndpoints.wallets);
    return WalletSummary.fromJson(resp.data as Map<String, dynamic>);
  }

  // POC mock data — 4 realistic wallets
  WalletSummary _mockWallets() {
    const wallets = [
      Wallet(
        id: 'w1',
        name: 'Checking Account',
        type: WalletType.checking,
        balance: 2150.45,
        currency: 'USD',
        color: '#5DD62C',
        icon: 'landmark',
      ),
      Wallet(
        id: 'w2',
        name: 'Savings Account',
        type: WalletType.savings,
        balance: 5840.20,
        currency: 'USD',
        color: '#3b82f6',
        icon: 'piggy-bank',
      ),
      Wallet(
        id: 'w3',
        name: 'Cash',
        type: WalletType.cash,
        balance: 85.00,
        currency: 'USD',
        color: '#f59e0b',
        icon: 'banknote',
      ),
      Wallet(
        id: 'w4',
        name: 'Credit Card',
        type: WalletType.credit,
        balance: -320.15,
        currency: 'USD',
        color: '#ef4444',
        icon: 'credit-card',
      ),
    ];

    const totalAssets = 2150.45 + 5840.20 + 85.00;
    const totalLiabilities = 320.15;
    const netWorth = totalAssets - totalLiabilities;

    return const WalletSummary(
      wallets: wallets,
      netWorth: netWorth,
      totalAssets: totalAssets,
      totalLiabilities: totalLiabilities,
    );
  }
}
