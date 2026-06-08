import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../groups/presentation/providers/groups_provider.dart';
import '../../domain/entities/expense_entity.dart';
import '../providers/expenses_provider.dart';
import '../widgets/split_method_selector.dart';

class AddExpensePage extends ConsumerStatefulWidget {
  const AddExpensePage({super.key, required this.groupId});
  final String groupId;

  @override
  ConsumerState<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends ConsumerState<AddExpensePage> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  ExpenseCategory _category = ExpenseCategory.other;
  SplitMethod _splitMethod = SplitMethod.equal;
  DateTime _expenseDate = DateTime.now();
  bool _loading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final amountText = _amountController.text.trim();
    if (title.isEmpty || amountText.isEmpty) return;

    final amountPaise = CurrencyFormatter.toPaise(amountText);
    if (amountPaise == null || amountPaise <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }

    setState(() => _loading = true);

    final user = await ref.read(currentUserProvider.future);
    if (user == null || !mounted) return;

    final members = await ref.read(groupMembersProvider(widget.groupId).future);
    final memberIds = members.map((m) => m.userId).toList();
    if (!memberIds.contains(user.id)) memberIds.add(user.id);

    // Build equal splits
    final splitAmount = amountPaise ~/ memberIds.length;
    final remainder = amountPaise - (splitAmount * memberIds.length);
    final splits = memberIds.asMap().entries.map((e) {
      final extra = e.key == 0 ? remainder : 0;
      return {
        'user_id': e.value,
        'owed_amount_paise': splitAmount + extra,
      };
    }).toList();

    final result = await ref.read(expensesRepoProvider).addExpense(
          groupId: widget.groupId,
          title: title,
          amountPaise: amountPaise,
          paidById: user.id,
          category: _category,
          expenseDate: _expenseDate,
          splitMethod: _splitMethod,
          splits: splits,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _loading = false);

    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message), backgroundColor: AppColors.negative),
      ),
      (_) {
        ref.invalidate(groupExpensesProvider(widget.groupId));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense added!')),
        );
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'What was it for? *'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
            decoration: InputDecoration(
              labelText: 'Amount *',
              prefixText: '₹ ',
              prefixStyle: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 24),
          // Category picker
          Text('Category', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ExpenseCategory.values.map((c) {
              final emoji = _categoryEmoji(c);
              return ChoiceChip(
                label: Text('$emoji ${c.name[0].toUpperCase()}${c.name.substring(1)}'),
                selected: _category == c,
                onSelected: (_) => setState(() => _category = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          // Date picker
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_rounded),
            title: Text(DateFormat('dd MMM yyyy').format(_expenseDate)),
            subtitle: const Text('Date'),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _expenseDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _expenseDate = picked);
            },
          ),
          const SizedBox(height: 16),
          // Split method
          Text('Split Method', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          SplitMethodSelector(
            selected: _splitMethod,
            onSelected: (m) => setState(() => _splitMethod = m),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(
                    height: 20, width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Save Expense'),
          ),
        ],
      ),
    );
  }

  String _categoryEmoji(ExpenseCategory c) => switch (c) {
        ExpenseCategory.food => '🍔',
        ExpenseCategory.travel => '✈️',
        ExpenseCategory.rent => '🏠',
        ExpenseCategory.utilities => '⚡',
        ExpenseCategory.entertainment => '🎬',
        ExpenseCategory.groceries => '🛒',
        ExpenseCategory.healthcare => '💊',
        ExpenseCategory.shopping => '🛍️',
        ExpenseCategory.subscriptions => '📱',
        ExpenseCategory.other => '💰',
      };
}
