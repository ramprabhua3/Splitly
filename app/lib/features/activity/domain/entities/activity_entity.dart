import 'package:equatable/equatable.dart';

enum ActivityAction {
  expenseCreated, expenseUpdated, expenseDeleted,
  settlementInitiated, settlementConfirmed, settlementDisputed,
  memberJoined, memberLeft, groupCreated, groupArchived,
}

class ActivityEntity extends Equatable {
  const ActivityEntity({
    required this.id,
    required this.groupId,
    this.actorId,
    required this.actorName,
    this.actorAvatarUrl,
    required this.action,
    this.entityId,
    this.entityType,
    this.metadata,
    required this.createdAt,
    this.reactions = const [],
  });

  final String id;
  final String groupId;
  final String? actorId;
  final String actorName;
  final String? actorAvatarUrl;
  final ActivityAction action;
  final String? entityId;
  final String? entityType;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final List<ReactionEntity> reactions;

  @override
  List<Object?> get props => [id, groupId, action, createdAt];
}

class ReactionEntity extends Equatable {
  const ReactionEntity({
    required this.emoji,
    required this.count,
    required this.reactedByMe,
  });

  final String emoji;
  final int count;
  final bool reactedByMe;

  @override
  List<Object?> get props => [emoji, count];
}
