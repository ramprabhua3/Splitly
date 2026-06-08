import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/settlement_entity.dart';
import '../models/settlement_model.dart';

class SettlementsRemoteDataSource {
  const SettlementsRemoteDataSource(this._client);
  final SupabaseClient _client;

  Future<Map<String, dynamic>> initiateSettlement({
    required String groupId,
    required String payeeId,
    required int amountPaise,
    required SettlementMethod method,
    String? notes,
  }) async {
    try {
      final response = await _client.functions.invoke(
        SupabaseConstants.fnInitiateSettlement,
        body: {
          'group_id': groupId,
          'payee_id': payeeId,
          'amount_paise': amountPaise,
          'method': method.name,
          if (notes != null) 'notes': notes,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw ServerException(code: 'INITIATE_SETTLEMENT_FAILED', message: e.toString());
    }
  }

  Future<SettlementModel> confirmSettlement({
    required String settlementId,
    required bool confirm,
  }) async {
    try {
      final response = await _client.functions.invoke(
        SupabaseConstants.fnConfirmSettlement,
        body: {
          'settlement_id': settlementId,
          'action': confirm ? 'confirm' : 'dispute',
        },
      );
      return SettlementModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ServerException(code: 'CONFIRM_SETTLEMENT_FAILED', message: e.toString());
    }
  }

  Future<List<SettlementModel>> getSettlements({
    required String groupId,
    SettlementStatus? status,
  }) async {
    try {
      var query = _client
          .from(SupabaseConstants.settlementsTable)
          .select('''
            *,
            payer:users!payer_id(display_name, avatar_url),
            payee:users!payee_id(display_name, avatar_url)
          ''')
          .eq('group_id', groupId)
          .order('initiated_at', ascending: false);

      if (status != null) {
        query = query.eq('status', status.name);
      }

      final rows = await query;
      return rows.map((r) => SettlementModel.fromJson(r)).toList();
    } catch (e) {
      throw ServerException(code: 'GET_SETTLEMENTS_FAILED', message: e.toString());
    }
  }

  Future<SettlementModel> getSettlement(String settlementId) async {
    final row = await _client
        .from(SupabaseConstants.settlementsTable)
        .select('''
          *,
          payer:users!payer_id(display_name, avatar_url),
          payee:users!payee_id(display_name, avatar_url)
        ''')
        .eq('id', settlementId)
        .single();
    return SettlementModel.fromJson(row);
  }

  Stream<List<SettlementModel>> watchSettlements(String groupId) {
    return _client
        .from(SupabaseConstants.settlementsTable)
        .stream(primaryKey: ['id'])
        .eq('group_id', groupId)
        .map((rows) => rows.map((r) => SettlementModel.fromJson(r)).toList());
  }
}
