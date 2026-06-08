import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';

class HomeSummaryCard extends StatelessWidget {
  const HomeSummaryCard({
    super.key,
    required this.youOwePaise,
    required this.owedToYouPaise,
  });

  final int youOwePaise;
  final int owedToYouPaise;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: _BalanceTile(
                label: 'You owe',
                amountPaise: youOwePaise,
                color: AppColors.negative,
                bgColor: AppColors.negativeContainer,
              ),
            ),
            Container(width: 1, height: 48, color: AppColors.outline),
            Expanded(
              child: _BalanceTile(
                label: 'Owed to you',
                amountPaise: owedToYouPaise,
                color: AppColors.positive,
                bgColor: AppColors.positiveContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceTile extends StatelessWidget {
  const _BalanceTile({
    required this.label,
    required this.amountPaise,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final int amountPaise;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: amountPaise == 0 ? null : bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            CurrencyFormatter.fromPaise(amountPaise),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: amountPaise == 0 ? AppColors.settled : color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}
