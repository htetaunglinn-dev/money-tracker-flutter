/// Domain models for the wallets feature.
/// Mirrors the shape of GET /api/wallets on the backend.
library;

class WalletType {
  WalletType._();
  static const String checking = 'checking';
  static const String savings = 'savings';
  static const String cash = 'cash';
  static const String credit = 'credit';
}

class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.currency,
    required this.color,
    required this.icon,
  });

  final String id;
  final String name;
  final String type; // 'checking' | 'savings' | 'cash' | 'credit'
  final double balance;
  final String currency;
  final String color;
  final String icon;

  bool get isCredit => type == WalletType.credit;

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
        id: json['_id'] as String? ?? json['id'] as String? ?? '',
        name: json['name'] as String,
        type: json['type'] as String? ?? WalletType.checking,
        balance: (json['balance'] as num).toDouble(),
        currency: json['currency'] as String? ?? 'USD',
        color: json['color'] as String? ?? '#5DD62C',
        icon: json['icon'] as String? ?? 'wallet',
      );
}

class WalletSummary {
  const WalletSummary({
    required this.wallets,
    required this.netWorth,
    required this.totalAssets,
    required this.totalLiabilities,
  });

  final List<Wallet> wallets;
  final double netWorth;
  final double totalAssets;
  final double totalLiabilities;

  factory WalletSummary.fromJson(Map<String, dynamic> json) {
    final list = (json['wallets'] as List<dynamic>)
        .map((e) => Wallet.fromJson(e as Map<String, dynamic>))
        .toList();
    return WalletSummary(
      wallets: list,
      netWorth: (json['netWorth'] as num).toDouble(),
      totalAssets: (json['totalAssets'] as num).toDouble(),
      totalLiabilities: (json['totalLiabilities'] as num).toDouble(),
    );
  }
}
