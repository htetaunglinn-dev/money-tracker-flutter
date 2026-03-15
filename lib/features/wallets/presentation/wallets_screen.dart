import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/category_icons.dart' show categoryIcon;
import '../../../core/utils/currency_formatter.dart' show formatCurrency;
import '../domain/wallet_models.dart';
import 'wallets_notifier.dart';

class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletsAsync = ref.watch(walletsDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallets'),
        centerTitle: false,
      ),
      body: RefreshIndicator(
        color: AppColors.moneyGreen,
        onRefresh: () async => ref.invalidate(walletsDataProvider),
        child: walletsAsync.when(
          loading: () => const _ShimmerBody(),
          error: (e, _) => _ErrorView(
            onRetry: () => ref.invalidate(walletsDataProvider),
          ),
          data: (summary) => _WalletsBody(summary: summary),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Body
// ---------------------------------------------------------------------------

class _WalletsBody extends StatelessWidget {
  const _WalletsBody({required this.summary});
  final WalletSummary summary;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _NetWorthCard(summary: summary),
        const SizedBox(height: 24),
        Text(
          'My Wallets',
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 12),
        ...summary.wallets.map((w) => _WalletCard(wallet: w)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Net Worth Card
// ---------------------------------------------------------------------------

class _NetWorthCard extends StatelessWidget {
  const _NetWorthCard({required this.summary});
  final WalletSummary summary;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.moneyGreen.withAlpha(20),
        border: Border.all(color: AppColors.moneyGreen.withAlpha(60)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Net Worth', style: tt.bodySmall?.copyWith(color: Colors.white60)),
          const SizedBox(height: 6),
          Text(
            formatCurrency(summary.netWorth, 'USD'),
            style: tt.headlineMedium?.copyWith(
              color: AppColors.moneyGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.dividerDark, height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _NetWorthStat(
                  label: 'Assets',
                  value: summary.totalAssets,
                  color: AppColors.incomeColor,
                ),
              ),
              Container(width: 1, height: 36, color: AppColors.dividerDark),
              Expanded(
                child: _NetWorthStat(
                  label: 'Liabilities',
                  value: summary.totalLiabilities,
                  color: AppColors.expenseColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NetWorthStat extends StatelessWidget {
  const _NetWorthStat({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: tt.bodySmall?.copyWith(color: Colors.white60)),
        const SizedBox(height: 4),
        Text(
          formatCurrency(value, 'USD'),
          style: tt.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Wallet Card
// ---------------------------------------------------------------------------

class _WalletCard extends StatelessWidget {
  const _WalletCard({required this.wallet});
  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final color = _hexColor(wallet.color);
    final icon = categoryIcon(wallet.icon);
    final isNegative = wallet.balance < 0;
    final balanceColor = isNegative ? AppColors.expenseColor : Colors.white;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.dividerDark),
      ),
      child: Row(
        children: [
          // Icon box
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          // Name + type
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wallet.name,
                  style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  _typeLabel(wallet.type),
                  style: tt.bodySmall?.copyWith(color: Colors.white54),
                ),
              ],
            ),
          ),
          // Balance
          Text(
            formatCurrency(wallet.balance.abs(), wallet.currency),
            style: tt.titleMedium?.copyWith(
              color: balanceColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case WalletType.checking:
        return 'Checking';
      case WalletType.savings:
        return 'Savings';
      case WalletType.cash:
        return 'Cash';
      case WalletType.credit:
        return 'Credit Card';
      default:
        return type;
    }
  }

  Color _hexColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.moneyGreen;
    }
  }
}

// ---------------------------------------------------------------------------
// Shimmer
// ---------------------------------------------------------------------------

class _ShimmerBody extends StatelessWidget {
  const _ShimmerBody();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardDark,
      highlightColor: AppColors.dividerDark,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _shimmerBox(height: 160, radius: 16),
          const SizedBox(height: 24),
          _shimmerBox(height: 16, width: 80),
          const SizedBox(height: 12),
          _shimmerBox(height: 76, radius: 14),
          const SizedBox(height: 12),
          _shimmerBox(height: 76, radius: 14),
          const SizedBox(height: 12),
          _shimmerBox(height: 76, radius: 14),
          const SizedBox(height: 12),
          _shimmerBox(height: 76, radius: 14),
        ],
      ),
    );
  }

  Widget _shimmerBox({required double height, double? width, double radius = 8}) {
    return Container(
      height: height,
      width: width,
      margin: const EdgeInsets.only(bottom: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Error
// ---------------------------------------------------------------------------

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.expenseColor, size: 48),
          const SizedBox(height: 12),
          const Text('Failed to load wallets'),
          const SizedBox(height: 16),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
