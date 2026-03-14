import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/category_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../features/dashboard/domain/analytics_models.dart';
import 'reports_notifier.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(reportsPeriodProvider);
    final analyticsAsync = ref.watch(reportsAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        centerTitle: false,
      ),
      body: RefreshIndicator(
        color: AppColors.moneyGreen,
        onRefresh: () async => ref.invalidate(reportsAnalyticsProvider),
        child: Column(
          children: [
            _PeriodBar(selected: period),
            Expanded(
              child: analyticsAsync.when(
                loading: () => const _ShimmerBody(),
                error: (e, _) => _ErrorView(
                  onRetry: () => ref.invalidate(reportsAnalyticsProvider),
                ),
                data: (data) => _ReportsBody(data: data),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Period selector
// ---------------------------------------------------------------------------

class _PeriodBar extends ConsumerWidget {
  const _PeriodBar({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _PeriodChip(label: 'Week', value: AnalyticsPeriod.week, selected: selected),
          const SizedBox(width: 8),
          _PeriodChip(label: 'Month', value: AnalyticsPeriod.month, selected: selected),
          const SizedBox(width: 8),
          _PeriodChip(label: 'Year', value: AnalyticsPeriod.year, selected: selected),
        ],
      ),
    );
  }
}

class _PeriodChip extends ConsumerWidget {
  const _PeriodChip({
    required this.label,
    required this.value,
    required this.selected,
  });

  final String label;
  final String value;
  final String selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = selected == value;

    return GestureDetector(
      onTap: () => ref.read(reportsPeriodProvider.notifier).select(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.moneyGreen.withAlpha(40)
              : AppColors.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.moneyGreen : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? AppColors.moneyGreen : Colors.white54,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Body
// ---------------------------------------------------------------------------

class _ReportsBody extends StatelessWidget {
  const _ReportsBody({required this.data});

  final AnalyticsData data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _SummaryCard(summary: data.summary),
        const SizedBox(height: 20),
        if (data.expensesByCategory.isEmpty)
          const _NoExpensesView()
        else ...[
          _ExpensePieChart(categories: data.expensesByCategory),
          const SizedBox(height: 20),
          _CategoryBreakdown(categories: data.expensesByCategory),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Summary card
// ---------------------------------------------------------------------------

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatColumn(
              label: 'Income',
              value: formatCurrency(summary.totalIncome, 'USD'),
              color: AppColors.incomeColor,
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.dividerDark),
          Expanded(
            child: _StatColumn(
              label: 'Expenses',
              value: formatCurrency(summary.totalExpense, 'USD'),
              color: AppColors.expenseColor,
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.dividerDark),
          Expanded(
            child: _StatColumn(
              label: 'Balance',
              value: formatCurrency(summary.balance, 'USD'),
              color: summary.balance >= 0 ? AppColors.incomeColor : AppColors.expenseColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Pie chart
// ---------------------------------------------------------------------------

class _ExpensePieChart extends StatefulWidget {
  const _ExpensePieChart({required this.categories});

  final List<SpendingCategory> categories;

  @override
  State<_ExpensePieChart> createState() => _ExpensePieChartState();
}

class _ExpensePieChartState extends State<_ExpensePieChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.categories.fold<double>(0.0, (sum, c) => sum + c.total);
    final sections = widget.categories.asMap().entries.map((e) {
      final i = e.key;
      final cat = e.value;
      final isTouched = i == _touched;
      final color = _parseColor(cat.color);
      final pct = total > 0 ? (cat.total / total * 100) : 0.0;

      return PieChartSectionData(
        value: cat.total,
        color: color,
        radius: isTouched ? 72.0 : 60.0,
        showTitle: isTouched,
        title: '${pct.toStringAsFixed(0)}%',
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
    }).toList();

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
            'Expense Breakdown',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 48,
                sectionsSpace: 2,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        _touched = -1;
                        return;
                      }
                      _touched = response.touchedSection!.touchedSectionIndex;
                    });
                  },
                ),
              ),
            ),
          ),
          if (_touched >= 0 && _touched < widget.categories.length) ...[
            const SizedBox(height: 12),
            _TouchedCategoryLabel(
              category: widget.categories[_touched],
              total: total,
            ),
          ],
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }
}

class _TouchedCategoryLabel extends StatelessWidget {
  const _TouchedCategoryLabel({required this.category, required this.total});

  final SpendingCategory category;
  final double total;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (category.total / total * 100) : 0.0;
    final color = _parseColor(category.color);

    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          category.name,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const Spacer(),
        Text(
          '${formatCurrency(category.total, 'USD')} (${pct.toStringAsFixed(1)}%)',
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }
}

// ---------------------------------------------------------------------------
// Category breakdown list
// ---------------------------------------------------------------------------

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.categories});

  final List<SpendingCategory> categories;

  @override
  Widget build(BuildContext context) {
    final total = categories.fold<double>(0.0, (sum, c) => sum + c.total);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'By Category',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 12),
          ...categories.map((cat) => _CategoryRow(category: cat, total: total)),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.total});

  final SpendingCategory category;
  final double total;

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(category.color);
    final pct = total > 0 ? (category.total / total) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withAlpha(40),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(categoryIcon(category.icon), color: color, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                formatCurrency(category.total, 'USD'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 4,
              backgroundColor: AppColors.surfaceDark,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }
}

// ---------------------------------------------------------------------------
// Empty — no expenses in period
// ---------------------------------------------------------------------------

class _NoExpensesView extends StatelessWidget {
  const _NoExpensesView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Text(
          'No expenses in this period',
          style: TextStyle(color: Colors.white38, fontSize: 15),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Loading shimmer
// ---------------------------------------------------------------------------

class _ShimmerBody extends StatelessWidget {
  const _ShimmerBody();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardDark,
      highlightColor: AppColors.surfaceDark,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Summary card shimmer
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 20),
          // Pie chart area shimmer
          Container(
            height: 280,
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 20),
          // Category list shimmer
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ],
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
            'Could not load reports',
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
