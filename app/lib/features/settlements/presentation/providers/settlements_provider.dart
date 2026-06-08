import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../data/datasources/settlements_remote_datasource.dart';
import '../../data/repositories/settlements_repository_impl.dart';
import '../../domain/entities/settlement_entity.dart';

final _settlementsDsProvider = Provider(
    (ref) => SettlementsRemoteDataSource(ref.watch(supabaseClientProvider)));

final settlementsRepoProvider = Provider(
    (ref) => SettlementsRepositoryImpl(ref.watch(_settlementsDsProvider)));

final groupSettlementsProvider =
    FutureProvider.family<List<SettlementEntity>, String>((ref, groupId) async {
  final result = await ref.watch(settlementsRepoProvider).getSettlements(groupId: groupId);
  return result.fold((_) => [], (s) => s);
});

final settlementDetailProvider =
    FutureProvider.family<SettlementEntity?, String>((ref, id) async {
  final result = await ref.watch(settlementsRepoProvider).getSettlement(id);
  return result.fold((_) => null, (s) => s);
});
