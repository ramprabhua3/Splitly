import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../groups/presentation/providers/groups_provider.dart';
import '../../../groups/domain/entities/debt_entity.dart';
import '../widgets/debt_tile.dart';
import '../widgets/settle_sheet.dart';

class SettlementsPage extends ConsumerWidget {
  const SettlementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(myGroupsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settle Up')),
      body: groupsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (groups) {
          final activeGroups = groups.where((g) => !g.isSettled).toList();
          if (activeGroups.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded, size: 72, color: AppColors.positive),
                  SizedBox(height: 16),
                  Text("You're all settled up! 🎉",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: activeGroups.length,
            itemBuilder: (_, i) {
              final group = activeGroups[i];
              final debtsAsync = ref.watch(groupDebtsProvider(group.id));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, top: 16),
                    child: Text(group.name,
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  debtsAsync.when(
                    data: (debts) => Column(
                      children: debts.map((d) => DebtTile(
                        debt: d,
                        onSettle: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => SettleSheet(
                            debt: d,
                            groupId: group.id,
                          ),
                        ),
                      )).toList(),
                    ),
                    loading: () => const LinearProgressIndicator(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
