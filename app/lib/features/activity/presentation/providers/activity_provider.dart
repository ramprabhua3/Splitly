import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/constants/supabase_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/activity_entity.dart';

final groupActivityProvider =
    FutureProvider.family<List<ActivityEntity>, String>((ref, groupId) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final rows = await client
        .from(SupabaseConstants.activityTable)
        .select('''
          *,
          actor:users!actor_id(display_name, avatar_url)
        ''')
        .eq('group_id', groupId)
        .order('created_at', ascending: false)
        .limit(50);

    return rows
        .map((r) => ActivityEntity(
              id: r['id'] as String,
              groupId: r['group_id'] as String,
              actorId: r['actor_id'] as String?,
              actorName: (r['actor'] as Map?)?['display_name'] as String? ?? 'System',
              actorAvatarUrl: (r['actor'] as Map?)?['avatar_url'] as String?,
              action: ActivityAction.values.firstWhere(
                (a) =>
                    a.name ==
                    (r['action'] as String)
                        .replaceAllMapped(RegExp(r'_([a-z])'), (m) => m[1]!.toUpperCase()),
                orElse: () => ActivityAction.expenseCreated,
              ),
              entityId: r['entity_id'] as String?,
              entityType: r['entity_type'] as String?,
              metadata: r['metadata'] as Map<String, dynamic>?,
              createdAt: DateTime.parse(r['created_at'] as String),
            ))
        .toList();
  } catch (_) {
    return [];
  }
});
