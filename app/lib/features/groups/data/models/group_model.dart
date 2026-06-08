import '../../domain/entities/group_entity.dart';

class GroupModel extends GroupEntity {
  const GroupModel({
    required super.id,
    required super.name,
    super.description,
    required super.type,
    required super.status,
    required super.coverColor,
    super.avatarUrl,
    super.inviteToken,
    required super.createdBy,
    required super.createdAt,
    super.memberCount,
    super.totalSpendPaise,
    super.myBalancePaise,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) => GroupModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        type: GroupType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => GroupType.custom,
        ),
        status: GroupStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => GroupStatus.active,
        ),
        coverColor: json['cover_color'] as String? ?? '#6C63FF',
        avatarUrl: json['avatar_url'] as String?,
        inviteToken: json['invite_token'] as String?,
        createdBy: json['created_by'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        memberCount: json['member_count'] as int? ?? 0,
        totalSpendPaise: json['total_spend_paise'] as int? ?? 0,
        myBalancePaise: json['my_balance_paise'] as int? ?? 0,
      );

  Map<String, dynamic> toInsertJson() => {
        'name': name,
        'description': description,
        'type': type.name,
        'cover_color': coverColor,
      };
}
