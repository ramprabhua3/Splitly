import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/member_entity.dart';
import '../../domain/repositories/groups_repository.dart';
import '../datasources/groups_remote_datasource.dart';

class GroupsRepositoryImpl implements GroupsRepository {
  const GroupsRepositoryImpl(this._remote);
  final GroupsRemoteDataSource _remote;

  @override
  Future<Either<Failure, GroupEntity>> createGroup({
    required String name,
    required GroupType type,
    String? description,
    String? coverColor,
  }) async {
    try {
      final group = await _remote.createGroup(
          name: name, type: type, description: description, coverColor: coverColor);
      return Right(group);
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<GroupEntity>>> getMyGroups() async {
    try {
      return Right(await _remote.getMyGroups());
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, GroupEntity>> getGroup(String groupId) async {
    try {
      return Right(await _remote.getGroup(groupId));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, GroupEntity>> updateGroup({
    required String groupId,
    String? name,
    String? description,
    String? coverColor,
  }) async {
    try {
      return Right(await _remote.updateGroup(
          groupId: groupId, name: name, description: description, coverColor: coverColor));
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> archiveGroup(String groupId) async {
    try {
      await _remote.archiveGroup(groupId);
      return const Right(null);
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<MemberEntity>>> getMembers(String groupId) async {
    // TODO: implement via dedicated datasource method
    return const Right([]);
  }

  @override
  Future<Either<Failure, String>> generateInviteLink(String groupId) async {
    try {
      final token = await _remote.generateInviteLink(groupId);
      return Right('https://splitly.app/join/$token');
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, GroupEntity>> joinGroup(String inviteToken) async {
    try {
      return Right(await _remote.joinByToken(inviteToken));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> leaveGroup(String groupId) async {
    try {
      await _remote.leaveGroup(groupId);
      return const Right(null);
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> removeMember({required String groupId, required String userId}) async =>
      const Right(null); // TODO

  @override
  Future<Either<Failure, void>> promoteMember({required String groupId, required String userId}) async =>
      const Right(null); // TODO

  @override
  Future<Either<Failure, List<DebtEntity>>> getSimplifiedDebts(String groupId) async =>
      const Right([]); // TODO: debt graph algorithm

  @override
  Stream<List<GroupEntity>> watchMyGroups() => _remote.watchMyGroups();

  @override
  Stream<List<MemberEntity>> watchMembers(String groupId) => const Stream.empty(); // TODO
}
