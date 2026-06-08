import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/settlement_entity.dart';
import '../providers/settlements_provider.dart';

class SettlementDetailPage extends ConsumerWidget {
  const SettlementDetailPage({super.key, required this.settlementId});
  final String settlementId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settlementAsync = ref.watch(settlementDetailProvider(settlementId));

    return Scaffold(
      appBar: AppBar(title: const Text('Settlement')),
      body: settlementAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (settlement) {
          if (settlement == null) {
            return const Center(child: Text('Settlement not found'));
          }
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusBadge(status: settlement.status),
                const SizedBox(height: 24),
                Text(
                  CurrencyFormatter.fromPaise(settlement.amountPaise),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${settlement.payerName} → ${settlement.payeeName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd MMM yyyy, hh:mm a').format(settlement.initiatedAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (settlement.isPending) ...[
                  const Spacer(),
                  FilledButton(
                    onPressed: () => _confirm(context, ref, settlement),
                    child: const Text('Confirm Receipt'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _dispute(context, ref, settlement),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.negative,
                      side: const BorderSide(color: AppColors.negative),
                    ),
                    child: const Text('Dispute'),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirm(BuildContext ctx, WidgetRef ref, SettlementEntity s) async {
    await ref.read(settlementsRepoProvider).confirmSettlement(
          settlementId: s.id,
          confirm: true,
        );
    ref.invalidate(settlementDetailProvider(settlementId));
  }

  Future<void> _dispute(BuildContext ctx, WidgetRef ref, SettlementEntity s) async {
    await ref.read(settlementsRepoProvider).confirmSettlement(
          settlementId: s.id,
          confirm: false,
        );
    ref.invalidate(settlementDetailProvider(settlementId));
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final SettlementStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = switch (status) {
      SettlementStatus.initiated => ('Pending', AppColors.pending, const Color(0xFFFFF8E1)),
      SettlementStatus.confirmed => ('Confirmed', AppColors.positive, AppColors.positiveContainer),
      SettlementStatus.disputed => ('Disputed', AppColors.negative, AppColors.negativeContainer),
      SettlementStatus.cancelled => ('Cancelled', AppColors.settled, AppColors.surfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
