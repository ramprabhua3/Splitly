import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/settlement_entity.dart';

abstract interface class SettlementsRepository {
  Future<Either<Failure, Map<String, dynamic>>> initiateSettlement({
    required String groupId,
    required String payeeId,
    required int amountPaise,
    required SettlementMethod method,
    String? notes,
  });

  Future<Either<Failure, SettlementEntity>> confirmSettlement({
    required String settlementId,
    required bool confirm, // false = dispute
  });

  Future<Either<Failure, List<SettlementEntity>>> getSettlements({
    required String groupId,
    SettlementStatus? status,
  });

  Future<Either<Failure, SettlementEntity>> getSettlement(String settlementId);

  Stream<List<SettlementEntity>> watchSettlements(String groupId);
}
