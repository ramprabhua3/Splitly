import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../expenses/presentation/providers/expenses_provider.dart';
import '../../../expenses/presentation/widgets/expense_card.dart';
import '../../../settlements/presentation/widgets/debt_tile.dart';
import '../providers/groups_provider.dart';

class GroupDetailPage extends ConsumerStatefulWidget {
  const GroupDetailPage({
    super.key,
    required this.groupId,
    this.showSettings = false,
  });

  final String groupId;
  final bool showSettings;

  @override
  ConsumerState<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends ConsumerState<GroupDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupAsync = ref.watch(groupDetailProvider(widget.groupId));
    final membersAsync = ref.watch(groupMembersProvider(widget.groupId));
    final expensesAsync = ref.watch(groupExpensesProvider(widget.groupId));
    final debtsAsync = ref.watch(groupDebtsProvider(widget.groupId));

    return groupAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (group) {
        if (group == null) {
          return const Scaffold(body: Center(child: Text('Group not found')));
        }
        final coverColor =
            Color(int.parse(group.coverColor.replaceFirst('#', '0xFF')));

        return Scaffold(
          appBar: AppBar(
            title: Text(group.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () =>
                    context.push('${Routes.home}/group/${widget.groupId}/settings'),
              ),
            ],
            bottom: TabBar(
              controller: _tabs,
              tabs: const [
                Tab(text: 'Expenses'),
                Tab(text: 'Balances'),
                Tab(text: 'Activity'),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () =>
                context.push('${Routes.home}/group/${widget.groupId}/add-expense'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Expense'),
          ),
          body: TabBarView(
            controller: _tabs,
            children: [
              // Expenses tab
              expensesAsync.when(
                data: (expenses) => expenses.isEmpty
                    ? const Center(child: Text('No expenses yet. Add one!'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                        itemCount: expenses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => ExpenseCard(
                          expense: expenses[i],
                          onTap: () => context.push(
                            '${Routes.home}/group/${widget.groupId}/expense/${expenses[i].id}',
                          ),
                        ),
                      ),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
              ),

              // Balances tab
              debtsAsync.when(
                data: (debts) => debts.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded,
                                size: 64, color: AppColors.positive),
                            SizedBox(height: 12),
                            Text('All settled up! 🎉'),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: debts.length,
                        itemBuilder: (_, i) => DebtTile(debt: debts[i]),
                      ),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
              ),

              // Activity tab (placeholder — wired in activity feature)
              const Center(child: Text('Activity coming soon')),
            ],
          ),
        );
      },
    );
  }
}
