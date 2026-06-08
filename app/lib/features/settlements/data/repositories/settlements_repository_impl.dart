import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/settlement_entity.dart';
import '../../domain/repositories/settlements_repository.dart';
import '../datasources/settlements_remote_datasource.dart';

class SettlementsRepositoryImpl implements SettlementsRepository {
  const SettlementsRepositoryImpl(this._remote);
  final SettlementsRemoteDataSource _remote;

  @override
  Future<Either<Failure, Map<String, dynamic>>> initiateSettlement({
    required String groupId,
    required String payeeId,
    required int amountPaise,
    required SettlementMethod method,
    String? notes,
  }) async {
    try {
      final data = await _remote.initiateSettlement(
        groupId: groupId,
        payeeId: payeeId,
        amountPaise: amountPaise,
        method: method,
        notes: notes,
      );
      return Right(data);
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, SettlementEntity>> confirmSettlement({
    required String settlementId,
    required bool confirm,
  }) async {
    try {
      return Right(await _remote.confirmSettlement(
          settlementId: settlementId, confirm: confirm));
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<SettlementEntity>>> getSettlements({
    required String groupId,
    SettlementStatus? status,
  }) async {
    try {
      return Right(await _remote.getSettlements(groupId: groupId, status: status));
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, SettlementEntity>> getSettlement(String settlementId) async {
    try {
      return Right(await _remote.getSettlement(settlementId));
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Stream<List<SettlementEntity>> watchSettlements(String groupId) =>
      _remote.watchSettlements(groupId);
}
