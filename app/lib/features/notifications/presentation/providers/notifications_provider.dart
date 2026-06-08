import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/constants/supabase_constants.dart';
import '../../domain/entities/notification_entity.dart';

final notificationsProvider = FutureProvider<List<NotificationEntity>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final uid = client.auth.currentUser?.id;
  if (uid == null) return [];

  try {
    final rows = await client
        .from(SupabaseConstants.notificationsTable)
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(50);

    return rows
        .map((r) => NotificationEntity(
              id: r['id'] as String,
              type: NotificationType.values.firstWhere(
                (t) => t.name == (r['type'] as String).replaceAllMapped(
                  RegExp(r'_([a-z])'), (m) => m[1]!.toUpperCase()),
                orElse: () => NotificationType.general,
              ),
              title: r['title'] as String,
              body: r['body'] as String,
              deepLink: r['deep_link'] as String?,
              entityId: r['entity_id'] as String?,
              isRead: r['is_read'] as bool? ?? false,
              createdAt: DateTime.parse(r['created_at'] as String),
            ))
        .toList();
  } catch (_) {
    return [];
  }
});

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).maybeWhen(
        data: (ns) => ns.where((n) => !n.isRead).length,
        orElse: () => 0,
      );
});
