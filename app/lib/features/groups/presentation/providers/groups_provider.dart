import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../data/datasources/groups_remote_datasource.dart';
import '../../data/repositories/groups_repository_impl.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/member_entity.dart';

// Dependency wiring
final _groupsDsProvider = Provider(
    (ref) => GroupsRemoteDataSource(ref.watch(supabaseClientProvider)));

final groupsRepoProvider = Provider(
    (ref) => GroupsRepositoryImpl(ref.watch(_groupsDsProvider)));

// All groups for the current user
final myGroupsProvider = FutureProvider<List<GroupEntity>>((ref) async {
  final result = await ref.watch(groupsRepoProvider).getMyGroups();
  return result.fold((_) => [], (g) => g);
});

// Single group detail
final groupDetailProvider =
    FutureProvider.family<GroupEntity?, String>((ref, groupId) async {
  final result = await ref.watch(groupsRepoProvider).getGroup(groupId);
  return result.fold((_) => null, (g) => g);
});

// Members of a group
final groupMembersProvider =
    FutureProvider.family<List<MemberEntity>, String>((ref, groupId) async {
  final result = await ref.watch(groupsRepoProvider).getMembers(groupId);
  return result.fold((_) => [], (m) => m);
});

// Simplified debt graph
final groupDebtsProvider =
    FutureProvider.family<List<DebtEntity>, String>((ref, groupId) async {
  final result = await ref.watch(groupsRepoProvider).getSimplifiedDebts(groupId);
  return result.fold((_) => [], (d) => d);
});
