import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/category_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../domain/budget_models.dart';
import 'budget_notifier.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetAsync = ref.watch(budgetSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget'),
        centerTitle: false,
      ),
      body: RefreshIndicator(
        color: AppColors.moneyGreen,
        onRefresh: () async => ref.invalidate(budgetSummaryProvider),
        child: budgetAsync.when(
          loading: () => _ShimmerList(),
          error: (e, _) => _ErrorView(onRetry: () => ref.invalidate(budgetSummaryProvider)),
          data: (summary) => summary.budgets.isEmpty
              ? const _EmptyView()
              : _BudgetBody(summary: summary),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Body — summary header + budget cards
// ---------------------------------------------------------------------------

class _BudgetBody extends StatelessWidget {
  const _BudgetBody({required this.summary});

  final BudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _SummaryHeader(summary: summary),
        const SizedBox(height: 20),
        ...summary.budgets.map((b) => _BudgetCard(budget: b)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Summary header card
// ---------------------------------------------------------------------------

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.summary});

  final BudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final ratio = summary.overallRatio;
    final barColor = AppColors.budgetColor(ratio);
    final remaining = summary.totalRemaining;
    final isOver = remaining < 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Overview',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _HeaderStat(
                label: 'Total Budget',
                value: formatCurrency(summary.totalBudget, 'USD'),
                color: Colors.white,
              ),
              _HeaderStat(
                label: 'Spent',
                value: formatCurrency(summary.totalSpent, 'USD'),
                color: AppColors.expenseColor,
                alignRight: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.surfaceDark,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(ratio * 100).toStringAsFixed(0)}% used',
                style: TextStyle(color: barColor, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                isOver
                    ? 'Over by ${formatCurrency(remaining.abs(), 'USD')}'
                    : '${formatCurrency(remaining, 'USD')} remaining',
                style: TextStyle(
                  color: isOver ? AppColors.budgetDanger : Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.label,
    required this.value,
    required this.color,
    this.alignRight = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Budget card per category
// ---------------------------------------------------------------------------

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget});

  final Budget budget;

  @override
  Widget build(BuildContext context) {
    final catColor = _parseColor(budget.categoryColor);
    final ratio = budget.ratio;
    final barColor = AppColors.budgetColor(ratio);
    final isOver = budget.isOverBudget;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Category icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: catColor.withAlpha(40),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(categoryIcon(budget.categoryIcon), color: catColor, size: 20),
              ),
              const SizedBox(width: 12),
              // Name + amounts
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.categoryName,
                      style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatCurrency(budget.spent, 'USD')} / ${formatCurrency(budget.limit, 'USD')}',
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Percentage
              Text(
                '${(ratio * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  color: barColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: AppColors.surfaceDark,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          if (isOver) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Over by ${formatCurrency(budget.spent - budget.limit, 'USD')}',
                style: const TextStyle(color: AppColors.budgetDanger, fontSize: 11),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      final clean = hex.replaceAll('#', '');
      return Color(int.parse('FF$clean', radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }
}

// ---------------------------------------------------------------------------
// Loading shimmer
// ---------------------------------------------------------------------------

class _ShimmerList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardDark,
      highlightColor: AppColors.surfaceDark,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Summary header shimmer
          Container(
            height: 130,
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 20),
          // Budget card shimmers
          for (var i = 0; i < 5; i++) ...[
            Container(
              height: 88,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state
// ---------------------------------------------------------------------------

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No budgets set',
        style: TextStyle(color: Colors.white38, fontSize: 15),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Error state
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
          const Text(
            'Could not load budgets',
            style: TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry', style: TextStyle(color: AppColors.moneyGreen)),
          ),
        ],
      ),
    );
  }
}
