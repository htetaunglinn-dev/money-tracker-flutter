import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/category_icons.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/analytics_models.dart';

class SpendingByCategory extends StatelessWidget {
  const SpendingByCategory({
    super.key,
    required this.categories,
    required this.totalExpense,
    required this.currency,
  });

  final List<SpendingCategory> categories;
  final double totalExpense;
  final String currency;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Text('No spending data', style: TextStyle(color: Colors.white38)),
        ),
      );
    }

    return Column(
      children: categories
          .take(5)
          .map((cat) => _CategoryBar(
                cat: cat,
                totalExpense: totalExpense,
                currency: currency,
              ))
          .toList(),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.cat,
    required this.totalExpense,
    required this.currency,
  });

  final SpendingCategory cat;
  final double totalExpense;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final catColor = _parseColor(cat.color);
    final ratio = totalExpense > 0 ? (cat.total / totalExpense).clamp(0.0, 1.0) : 0.0;
    final pct = (ratio * 100).toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            children: [
              // Icon
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: catColor.withAlpha(40),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(categoryIcon(cat.icon), color: catColor, size: 16),
              ),
              const SizedBox(width: 10),
              // Name + count
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat.name,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      '${cat.count} ${cat.count == 1 ? 'transaction' : 'transactions'}',
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),
              // Amount + pct
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatCurrency(cat.total, currency),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '$pct%',
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 4,
              backgroundColor: AppColors.dividerDark,
              valueColor: AlwaysStoppedAnimation<Color>(catColor),
            ),
          ),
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
