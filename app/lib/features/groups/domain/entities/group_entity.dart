import 'package:equatable/equatable.dart';

enum GroupType { flat, trip, household, custom }
enum GroupStatus { active, archived }

class GroupEntity extends Equatable {
  const GroupEntity({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    required this.status,
    required this.coverColor,
    this.avatarUrl,
    this.inviteToken,
    required this.createdBy,
    required this.createdAt,
    this.memberCount = 0,
    this.totalSpendPaise = 0,
    this.myBalancePaise = 0,
  });

  final String id;
  final String name;
  final String? description;
  final GroupType type;
  final GroupStatus status;
  final String coverColor;
  final String? avatarUrl;
  final String? inviteToken;
  final String createdBy;
  final DateTime createdAt;
  final int memberCount;
  final int totalSpendPaise;
  final int myBalancePaise;

  bool get isActive => status == GroupStatus.active;
  bool get iOweMoney => myBalancePaise < 0;
  bool get owedMoney => myBalancePaise > 0;
  bool get isSettled => myBalancePaise == 0;

  @override
  List<Object?> get props => [id, name, type, status, myBalancePaise];
}
