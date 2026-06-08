import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../groups/domain/entities/debt_entity.dart';

class DebtTile extends StatelessWidget {
  const DebtTile({super.key, required this.debt, this.onSettle});

  final DebtEntity debt;
  final VoidCallback? onSettle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text: debt.debtorName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const TextSpan(text: ' owes '),
                        TextSpan(
                          text: debt.creditorName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.fromPaise(debt.amountPaise),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.negative,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            if (onSettle != null)
              FilledButton(
                onPressed: onSettle,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(80, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: const Text('Settle'),
              ),
          ],
        ),
      ),
    );
  }
}
