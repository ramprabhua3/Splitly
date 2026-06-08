import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/groups_provider.dart';
import '../widgets/group_card.dart';
import '../widgets/home_summary_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(myGroupsProvider);
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Splitly'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(Routes.notifications),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myGroupsProvider.future),
        child: CustomScrollView(
          slivers: [
            // Balance summary card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: groupsAsync.when(
                  data: (groups) {
                    final totalOwed = groups
                        .where((g) => g.myBalancePaise < 0)
                        .fold(0, (sum, g) => sum + g.myBalancePaise.abs());
                    final totalOwe = groups
                        .where((g) => g.myBalancePaise > 0)
                        .fold(0, (sum, g) => sum + g.myBalancePaise);
                    return HomeSummaryCard(
                      youOwePaise: totalOwed,
                      owedToYouPaise: totalOwe,
                    );
                  },
                  loading: () => const SizedBox(height: 100),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),

            // Section header
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Your Groups',
                        style: Theme.of(context).textTheme.titleMedium),
                    TextButton.icon(
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New'),
                      onPressed: () => context.push('${Routes.home}/create-group'),
                    ),
                  ],
                ),
              ),
            ),

            // Groups list
            groupsAsync.when(
              data: (groups) {
                if (groups.isEmpty) {
                  return SliverFillRemaining(
                    child: _EmptyState(
                      onCreateGroup: () =>
                          context.push('${Routes.home}/create-group'),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: groups.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => GroupCard(
                      group: groups[i],
                      onTap: () =>
                          context.push('${Routes.home}/group/${groups[i].id}'),
                    ),
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverFillRemaining(
                child: Center(child: Text('Error: $e')),
              ),
            ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreateGroup});
  final VoidCallback onCreateGroup;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.group_rounded, size: 72, color: AppColors.primaryContainer),
            const SizedBox(height: 16),
            Text('No groups yet',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Create a group for your flat, next trip, or any shared expense.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create a Group'),
              onPressed: onCreateGroup,
            ),
          ],
        ),
      ),
    );
  }
}
