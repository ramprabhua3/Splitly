import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_entity.dart';
import '../providers/expenses_provider.dart';

class ExpenseDetailPage extends ConsumerWidget {
  const ExpenseDetailPage({
    super.key,
    required this.groupId,
    required this.expenseId,
  });

  final String groupId;
  final String expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseAsync = ref.watch(expenseDetailProvider(expenseId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {}, // TODO: navigate to edit
          ),
        ],
      ),
      body: expenseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (expense) {
          if (expense == null) {
            return const Center(child: Text('Expense not found'));
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Header
              Text(expense.title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                CurrencyFormatter.fromPaise(expense.amountPaise),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: AppColors.primary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Paid by ${expense.paidByName} · ${DateFormat('dd MMM yyyy').format(expense.expenseDate)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              const Divider(),
              // Splits
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('Split Details',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              ...expense.splits.map((s) => _SplitRow(split: s)),
              if (expense.notes != null) ...[
                const SizedBox(height: 24),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notes', style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: 4),
                      Text(expense.notes!),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SplitRow extends StatelessWidget {
  const _SplitRow({required this.split});
  final ExpenseSplitEntity split;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryContainer,
            child: Text(
              split.displayName[0].toUpperCase(),
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(split.displayName)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.fromPaise(split.owedAmountPaise),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (split.isSettled)
                Text('Settled', style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.positive)),
            ],
          ),
        ],
      ),
    );
  }
}
