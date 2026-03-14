import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_helpers.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_notifier.dart';
import 'dashboard_notifier.dart';
import 'widgets/period_selector.dart';
import 'widgets/recent_transactions_list.dart';
import 'widgets/spending_by_category.dart';
import 'widgets/summary_row.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final period = ref.watch(dashboardPeriodProvider);
    final analyticsAsync = ref.watch(dashboardAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MoneyTracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () =>
                ref.read(authNotifierProvider.notifier).signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.moneyGreen,
        onRefresh: () => ref.refresh(dashboardAnalyticsProvider.future),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Greeting + period selector
                  _Header(user: user, period: period, ref: ref),
                  const SizedBox(height: 20),

                  // Summary + transactions + categories
                  analyticsAsync.when(
                    data: (data) => _Body(
                      data: data,
                      currency: user?.currency ?? 'USD',
                    ),
                    loading: () => const _LoadingSkeleton(),
                    error: (e, _) => _ErrorState(
                      message: e.toString(),
                      onRetry: () =>
                          ref.refresh(dashboardAnalyticsProvider.future),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.user, required this.period, required this.ref});

  final AppUser? user;
  final String period;
  final WidgetRef ref;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_greeting${user != null ? ", ${user!.name.split(' ').first}" : ""}',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                formatMonthYear(DateTime.now()),
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ],
          ),
        ),
        PeriodSelector(
          selected: period,
          onSelected: (p) =>
              ref.read(dashboardPeriodProvider.notifier).select(p),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Body (data loaded)
// ---------------------------------------------------------------------------

class _Body extends StatelessWidget {
  const _Body({required this.data, required this.currency});

  final dynamic data; // AnalyticsData
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SummaryRow(summary: data.summary, currency: currency),
        const SizedBox(height: 28),
        _SectionHeader(title: 'Recent Transactions'),
        const SizedBox(height: 12),
        RecentTransactionsList(
          transactions: data.recentTransactions,
          currency: currency,
        ),
        const SizedBox(height: 28),
        _SectionHeader(title: 'Top Spending'),
        const SizedBox(height: 12),
        SpendingByCategory(
          categories: data.expensesByCategory,
          totalExpense: data.summary.totalExpense,
          currency: currency,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Supporting widgets
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white38, size: 48),
            const SizedBox(height: 12),
            const Text('Could not load data',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(message,
                style: const TextStyle(color: Colors.white38, fontSize: 12),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.moneyGreen),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardDark,
      highlightColor: AppColors.surfaceDark,
      child: Column(
        children: [
          _shimmerBox(height: 100, radius: 16),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _shimmerBox(height: 72, radius: 14)),
              const SizedBox(width: 12),
              Expanded(child: _shimmerBox(height: 72, radius: 14)),
            ],
          ),
          const SizedBox(height: 28),
          _shimmerBox(height: 16, radius: 8, width: 160),
          const SizedBox(height: 12),
          for (var i = 0; i < 4; i++) ...[
            _shimmerBox(height: 64, radius: 12),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _shimmerBox(
          {required double height,
          required double radius,
          double? width}) =>
      Container(
        width: width,
        height: height,
        margin: const EdgeInsets.only(bottom: 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}
