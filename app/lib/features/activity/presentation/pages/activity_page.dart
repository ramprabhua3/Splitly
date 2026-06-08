import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../groups/presentation/providers/groups_provider.dart';
import '../providers/activity_provider.dart';
import '../../domain/entities/activity_entity.dart';

class ActivityPage extends ConsumerWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(myGroupsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: groupsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (groups) {
          if (groups.isEmpty) {
            return const Center(child: Text('No activity yet'));
          }
          // Show activity from all groups, pick first group for now
          final firstGroupId = groups.first.id;
          final activityAsync = ref.watch(groupActivityProvider(firstGroupId));

          return activityAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (activities) {
              if (activities.isEmpty) {
                return const Center(child: Text('Nothing here yet'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: activities.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) => _ActivityItem(activity: activities[i]),
              );
            },
          );
        },
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({required this.activity});
  final ActivityEntity activity;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _actionStyle(activity.action);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.12),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(_describe(activity), style: Theme.of(context).textTheme.bodyMedium),
      subtitle: Text(
        _timeAgo(activity.createdAt),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  String _describe(ActivityEntity a) {
    final meta = a.metadata ?? {};
    return switch (a.action) {
      ActivityAction.expenseCreated =>
        '${a.actorName} added "${meta['title'] ?? 'expense'}"',
      ActivityAction.settlementInitiated =>
        '${a.actorName} initiated a settlement',
      ActivityAction.settlementConfirmed =>
        '${a.actorName} confirmed a payment',
      ActivityAction.memberJoined => '${a.actorName} joined the group',
      _ => '${a.actorName} made a change',
    };
  }

  (IconData, Color) _actionStyle(ActivityAction action) => switch (action) {
        ActivityAction.expenseCreated => (Icons.receipt_rounded, AppColors.primary),
        ActivityAction.expenseUpdated => (Icons.edit_rounded, AppColors.secondary),
        ActivityAction.expenseDeleted => (Icons.delete_rounded, AppColors.negative),
        ActivityAction.settlementInitiated => (Icons.payments_rounded, AppColors.pending),
        ActivityAction.settlementConfirmed => (Icons.check_circle_rounded, AppColors.positive),
        ActivityAction.settlementDisputed => (Icons.error_rounded, AppColors.negative),
        ActivityAction.memberJoined => (Icons.person_add_rounded, AppColors.positive),
        ActivityAction.memberLeft => (Icons.person_remove_rounded, AppColors.settled),
        _ => (Icons.info_rounded, AppColors.settled),
      };

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return DateFormat('dd MMM').format(dt);
  }
}
