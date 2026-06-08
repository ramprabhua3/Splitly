import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/constants/supabase_constants.dart';
import '../providers/notifications_provider.dart';
import '../../domain/entities/notification_entity.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => _markAllRead(ref),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (notifications) {
          if (notifications.isEmpty) {
            return const Center(child: Text('No notifications yet'));
          }
          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => _NotificationTile(
              notification: notifications[i],
              onTap: () {
                _markRead(ref, notifications[i].id);
                final link = notifications[i].deepLink;
                if (link != null) context.push(link);
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _markRead(WidgetRef ref, String id) async {
    await ref.read(supabaseClientProvider)
        .from(SupabaseConstants.notificationsTable)
        .update({'is_read': true})
        .eq('id', id);
    ref.invalidate(notificationsProvider);
  }

  Future<void> _markAllRead(WidgetRef ref) async {
    final uid = ref.read(supabaseClientProvider).auth.currentUser?.id;
    if (uid == null) return;
    await ref.read(supabaseClientProvider)
        .from(SupabaseConstants.notificationsTable)
        .update({'is_read': true})
        .eq('user_id', uid);
    ref.invalidate(notificationsProvider);
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});
  final NotificationEntity notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: notification.isRead ? null : Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(_icon(notification.type), size: 20),
      ),
      title: Text(notification.title, style: Theme.of(context).textTheme.titleSmall),
      subtitle: Text(notification.body, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Text(
        _timeAgo(notification.createdAt),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  IconData _icon(NotificationType t) => switch (t) {
        NotificationType.expenseAdded => Icons.receipt_rounded,
        NotificationType.settlementInitiated => Icons.payments_rounded,
        NotificationType.settlementConfirmed => Icons.check_circle_rounded,
        NotificationType.paymentReminder => Icons.alarm_rounded,
        NotificationType.groupInvite => Icons.group_add_rounded,
        _ => Icons.notifications_rounded,
      };

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    return DateFormat('dd MMM').format(dt);
  }
}
