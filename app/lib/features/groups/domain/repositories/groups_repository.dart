import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/debt_entity.dart';
import '../entities/group_entity.dart';
import '../entities/member_entity.dart';

abstract interface class GroupsRepository {
  Future<Either<Failure, GroupEntity>> createGroup({
    required String name,
    required GroupType type,
    String? description,
    String? coverColor,
  });

  Future<Either<Failure, List<GroupEntity>>> getMyGroups();

  Future<Either<Failure, GroupEntity>> getGroup(String groupId);

  Future<Either<Failure, GroupEntity>> updateGroup({
    required String groupId,
    String? name,
    String? description,
    String? coverColor,
  });

  Future<Either<Failure, void>> archiveGroup(String groupId);

  Future<Either<Failure, List<MemberEntity>>> getMembers(String groupId);

  Future<Either<Failure, String>> generateInviteLink(String groupId);

  Future<Either<Failure, GroupEntity>> joinGroup(String inviteToken);

  Future<Either<Failure, void>> leaveGroup(String groupId);

  Future<Either<Failure, void>> removeMember({
    required String groupId,
    required String userId,
  });

  Future<Either<Failure, void>> promoteMember({
    required String groupId,
    required String userId,
  });

  Future<Either<Failure, List<DebtEntity>>> getSimplifiedDebts(String groupId);

  Stream<List<GroupEntity>> watchMyGroups();

  Stream<List<MemberEntity>> watchMembers(String groupId);
}
