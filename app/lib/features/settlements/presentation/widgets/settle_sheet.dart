import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/upi_launcher.dart';
import '../../../groups/domain/entities/debt_entity.dart';
import '../../domain/entities/settlement_entity.dart';
import '../providers/settlements_provider.dart';

class SettleSheet extends ConsumerStatefulWidget {
  const SettleSheet({super.key, required this.debt, required this.groupId});

  final DebtEntity debt;
  final String groupId;

  @override
  ConsumerState<SettleSheet> createState() => _SettleSheetState();
}

class _SettleSheetState extends ConsumerState<SettleSheet> {
  bool _loading = false;
  SettlementMethod _method = SettlementMethod.upi;

  Future<void> _settle() async {
    setState(() => _loading = true);

    final result = await ref.read(settlementsRepoProvider).initiateSettlement(
          groupId: widget.groupId,
          payeeId: widget.debt.creditorId,
          amountPaise: widget.debt.amountPaise,
          method: _method,
        );

    if (!mounted) return;

    await result.fold(
      (f) async {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(f.message), backgroundColor: AppColors.negative),
        );
      },
      (data) async {
        setState(() => _loading = false);

        if (_method == SettlementMethod.upi && widget.debt.creditorVpa != null) {
          // Launch UPI app
          try {
            await UpiLauncher.pay(
              vpa: widget.debt.creditorVpa!,
              payeeName: widget.debt.creditorName,
              amountPaise: widget.debt.amountPaise,
              transactionRef: (data['settlement_id'] as String).substring(0, 8),
            );
          } catch (_) {
            // UPI app not available — user can still mark settled manually
          }
        }

        if (!mounted) return;
        Navigator.pop(context); // close sheet
        context.push('${Routes.settle}/${data['settlement_id']}');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 8, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settle with ${widget.debt.creditorName}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatter.fromPaise(widget.debt.amountPaise),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppColors.primary,
                ),
          ),
          const SizedBox(height: 24),
          // Method selector
          Text('Pay via', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              _MethodTile(
                label: 'UPI',
                icon: Icons.account_balance_wallet_rounded,
                selected: _method == SettlementMethod.upi,
                onTap: () => setState(() => _method = SettlementMethod.upi),
              ),
              const SizedBox(width: 8),
              _MethodTile(
                label: 'Cash / Bank',
                icon: Icons.currency_rupee_rounded,
                selected: _method == SettlementMethod.cash,
                onTap: () => setState(() => _method = SettlementMethod.cash),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _loading ? null : _settle,
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    _method == SettlementMethod.upi ? 'Pay with UPI ▶' : 'Mark as Settled',
                  ),
          ),
        ],
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
            border: Border.all(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? AppColors.primary : AppColors.onSurfaceVariant),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
