import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_entity.dart';

class ExpenseCard extends StatelessWidget {
  const ExpenseCard({super.key, required this.expense, required this.onTap});

  final ExpenseEntity expense;
  final VoidCallback onTap;

  static const Map<ExpenseCategory, String> _emojis = {
    ExpenseCategory.food: '🍔',
    ExpenseCategory.travel: '✈️',
    ExpenseCategory.rent: '🏠',
    ExpenseCategory.utilities: '⚡',
    ExpenseCategory.entertainment: '🎬',
    ExpenseCategory.groceries: '🛒',
    ExpenseCategory.healthcare: '💊',
    ExpenseCategory.shopping: '🛍️',
    ExpenseCategory.subscriptions: '📱',
    ExpenseCategory.other: '💰',
  };

  @override
  Widget build(BuildContext context) {
    final emoji = _emojis[expense.category] ?? '💰';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Paid by ${expense.paidByName} · '
                      '${DateFormat('dd MMM').format(expense.expenseDate)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Amount
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.fromPaise(expense.amountPaise),
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (expense.mySharePaise > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Your share: ${CurrencyFormatter.fromPaise(expense.mySharePaise)}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.negative,
                          ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
