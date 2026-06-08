import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/group_entity.dart';

class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.group, required this.onTap});

  final GroupEntity group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final coverColor = _parseColor(group.coverColor);
    final balance = group.myBalancePaise;
    final balanceColor = balance < 0
        ? AppColors.negative
        : balance > 0
            ? AppColors.positive
            : AppColors.settled;
    final balanceBg = balance < 0
        ? AppColors.negativeContainer
        : balance > 0
            ? AppColors.positiveContainer
            : null;
    final balanceText = balance < 0
        ? '-${CurrencyFormatter.fromPaise(balance.abs())}'
        : balance > 0
            ? '+${CurrencyFormatter.fromPaise(balance)}'
            : 'Settled';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Coloured left accent strip
              Container(width: 4, color: coverColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              group.name,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _TypeBadge(type: group.type),
                        ],
                      ),
                      if (group.description != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          group.description!,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${group.memberCount} members',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: balanceBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              balanceText,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: balanceColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.primary;
    }
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});
  final GroupType type;

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      GroupType.flat => '🏠 Flat',
      GroupType.trip => '✈️ Trip',
      GroupType.household => '🏡 House',
      GroupType.custom => '👥 Group',
    };
    return Text(label, style: Theme.of(context).textTheme.labelSmall);
  }
}
