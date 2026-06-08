import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/group_entity.dart';
import '../models/group_model.dart';

class GroupsRemoteDataSource {
  const GroupsRemoteDataSource(this._client);
  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  Future<GroupModel> createGroup({
    required String name,
    required GroupType type,
    String? description,
    String? coverColor,
  }) async {
    try {
      final row = await _client.from(SupabaseConstants.groupsTable).insert({
        'name': name,
        'type': type.name,
        'description': description,
        'cover_color': coverColor ?? '#6C63FF',
        'created_by': _uid,
      }).select().single();

      // Auto-add creator as admin
      await _client.from(SupabaseConstants.membersTable).insert({
        'group_id': row['id'],
        'user_id': _uid,
        'role': 'admin',
        'status': 'active',
      });

      return GroupModel.fromJson(row);
    } catch (e) {
      throw ServerException(code: 'CREATE_GROUP_FAILED', message: e.toString());
    }
  }

  Future<List<GroupModel>> getMyGroups() async {
    try {
      final rows = await _client
          .from(SupabaseConstants.groupsTable)
          .select('''
            *,
            group_members!inner(user_id),
            member_count:group_members(count)
          ''')
          .eq('group_members.user_id', _uid)
          .eq('group_members.status', 'active')
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false);

      return rows.map((r) => GroupModel.fromJson(r)).toList();
    } catch (e) {
      throw ServerException(code: 'GET_GROUPS_FAILED', message: e.toString());
    }
  }

  Future<GroupModel> getGroup(String groupId) async {
    try {
      final row = await _client
          .from(SupabaseConstants.groupsTable)
          .select()
          .eq('id', groupId)
          .single();
      return GroupModel.fromJson(row);
    } catch (e) {
      throw NotFoundException();
    }
  }

  Future<GroupModel> updateGroup({
    required String groupId,
    String? name,
    String? description,
    String? coverColor,
  }) async {
    final updates = <String, dynamic>{'updated_at': DateTime.now().toIso8601String()};
    if (name != null) updates['name'] = name;
    if (description != null) updates['description'] = description;
    if (coverColor != null) updates['cover_color'] = coverColor;

    final row = await _client
        .from(SupabaseConstants.groupsTable)
        .update(updates)
        .eq('id', groupId)
        .select()
        .single();
    return GroupModel.fromJson(row);
  }

  Future<void> archiveGroup(String groupId) async {
    await _client
        .from(SupabaseConstants.groupsTable)
        .update({'status': 'archived'})
        .eq('id', groupId);
  }

  Future<String> generateInviteLink(String groupId) async {
    final token = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final expires = DateTime.now().add(const Duration(days: 7)).toIso8601String();
    await _client.from(SupabaseConstants.groupsTable).update({
      'invite_token': token,
      'invite_expires': expires,
    }).eq('id', groupId);
    return token;
  }

  Future<GroupModel> joinByToken(String token) async {
    final row = await _client
        .from(SupabaseConstants.groupsTable)
        .select()
        .eq('invite_token', token)
        .maybeSingle();
    if (row == null) throw const NotFoundException('Invalid or expired invite link.');

    final expires = DateTime.parse(row['invite_expires'] as String);
    if (DateTime.now().isAfter(expires)) {
      throw const NotFoundException('This invite link has expired.');
    }

    await _client.from(SupabaseConstants.membersTable).upsert({
      'group_id': row['id'],
      'user_id': _uid,
      'role': 'member',
      'status': 'active',
    });
    return GroupModel.fromJson(row);
  }

  Future<void> leaveGroup(String groupId) async {
    await _client
        .from(SupabaseConstants.membersTable)
        .update({'status': 'left', 'left_at': DateTime.now().toIso8601String()})
        .eq('group_id', groupId)
        .eq('user_id', _uid);
  }

  Stream<List<GroupModel>> watchMyGroups() {
    return _client
        .from(SupabaseConstants.groupsTable)
        .stream(primaryKey: ['id'])
        .map((rows) => rows.map((r) => GroupModel.fromJson(r)).toList());
  }
}
