import 'package:equatable/equatable.dart';

enum MemberRole { admin, member }
enum MemberStatus { invited, active, left, removed }

class MemberEntity extends Equatable {
  const MemberEntity({
    required this.userId,
    required this.groupId,
    required this.displayName,
    this.avatarUrl,
    required this.role,
    required this.status,
    required this.joinedAt,
    this.netBalancePaise = 0,
    this.defaultVpa,
  });

  final String userId;
  final String groupId;
  final String displayName;
  final String? avatarUrl;
  final MemberRole role;
  final MemberStatus status;
  final DateTime joinedAt;
  final int netBalancePaise;
  final String? defaultVpa;

  bool get isAdmin => role == MemberRole.admin;
  bool get isActive => status == MemberStatus.active;

  @override
  List<Object?> get props => [userId, groupId, role, status];
}
