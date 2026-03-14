import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/category_icons.dart';
import '../domain/transaction_models.dart';
import 'quick_add_notifier.dart';

/// Shows the Quick-Add bottom sheet. Call this from any widget with a [BuildContext].
Future<bool> showQuickAddSheet(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _QuickAddSheet(),
  );
  return result ?? false;
}

class _QuickAddSheet extends ConsumerStatefulWidget {
  const _QuickAddSheet();

  @override
  ConsumerState<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<_QuickAddSheet> {
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _amountFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Reset form state when sheet opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(quickAddNotifierProvider);
      _amountFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(quickAddNotifierProvider);
    final notifier = ref.read(quickAddNotifierProvider.notifier);

    // Close sheet on successful submission
    ref.listen(quickAddNotifierProvider, (_, next) {
      if (next.submitted) Navigator.of(context).pop(true);
    });

    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          const Text(
            'Add Transaction',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Type toggle
          _TypeToggle(
            selected: formState.type,
            onChanged: notifier.setType,
          ),
          const SizedBox(height: 20),

          // Amount field
          _AmountField(
            controller: _amountCtrl,
            focusNode: _amountFocus,
            onChanged: notifier.setAmount,
          ),
          const SizedBox(height: 12),

          // Description field
          _DescriptionField(
            controller: _descCtrl,
            onChanged: notifier.setDescription,
          ),
          const SizedBox(height: 20),

          // Category picker
          const Text(
            'Category',
            style: TextStyle(fontSize: 13, color: Colors.white54),
          ),
          const SizedBox(height: 10),
          _CategoryPicker(
            type: formState.type,
            selected: formState.selectedCategory,
            onSelected: notifier.selectCategory,
          ),
          const SizedBox(height: 20),

          // Error message
          if (formState.error != null) ...[
            Text(
              formState.error!,
              style: const TextStyle(color: AppColors.expenseColor, fontSize: 12),
            ),
            const SizedBox(height: 12),
          ],

          // Submit button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: formState.isValid && !formState.isSubmitting
                  ? () => notifier.submit()
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.moneyGreen,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: formState.isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : const Text(
                      'Save',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Type toggle — Expense / Income
// ---------------------------------------------------------------------------

class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _toggleChip('expense', 'Expense', AppColors.expenseColor),
          _toggleChip('income', 'Income', AppColors.incomeColor),
        ],
      ),
    );
  }

  Widget _toggleChip(String value, String label, Color activeColor) {
    final isSelected = selected == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withAlpha(40) : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: isSelected
                ? Border.all(color: activeColor, width: 1)
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? activeColor : Colors.white54,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Amount field
// ---------------------------------------------------------------------------

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        prefixText: '\$ ',
        prefixStyle: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white54,
        ),
        hintText: '0.00',
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 28),
        filled: true,
        fillColor: AppColors.cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      onChanged: onChanged,
    );
  }
}

// ---------------------------------------------------------------------------
// Description field
// ---------------------------------------------------------------------------

class _DescriptionField extends StatelessWidget {
  const _DescriptionField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: 'Description',
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: AppColors.cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      onChanged: onChanged,
    );
  }
}

// ---------------------------------------------------------------------------
// Category picker
// ---------------------------------------------------------------------------

class _CategoryPicker extends ConsumerWidget {
  const _CategoryPicker({
    required this.type,
    required this.selected,
    required this.onSelected,
  });

  final String type;
  final TransactionCategory? selected;
  final ValueChanged<TransactionCategory> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(transactionCategoriesProvider(type));

    return categoriesAsync.when(
      loading: () => const SizedBox(
        height: 72,
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.moneyGreen,
            strokeWidth: 2,
          ),
        ),
      ),
      error: (e, _) => const Text(
        'Could not load categories',
        style: TextStyle(color: Colors.white38, fontSize: 12),
      ),
      data: (categories) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: categories.map((cat) {
          final catColor = _parseColor(cat.color);
          final isSelected = selected?.id == cat.id;
          return GestureDetector(
            onTap: () => onSelected(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? catColor.withAlpha(50)
                    : AppColors.cardDark,
                borderRadius: BorderRadius.circular(10),
                border: isSelected
                    ? Border.all(color: catColor, width: 1.5)
                    : Border.all(color: Colors.transparent, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(categoryIcon(cat.icon), color: catColor, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    cat.name,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? catColor : Colors.white70,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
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
