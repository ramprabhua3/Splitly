import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.phone,
    required super.displayName,
    super.avatarUrl,
    super.defaultVpaId,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        phone: json['phone'] as String,
        displayName: json['display_name'] as String? ?? 'New User',
        avatarUrl: json['avatar_url'] as String?,
        defaultVpaId: json['default_vpa_id'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone': phone,
        'display_name': displayName,
        'avatar_url': avatarUrl,
        'default_vpa_id': defaultVpaId,
      };

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
        id: entity.id,
        phone: entity.phone,
        displayName: entity.displayName,
        avatarUrl: entity.avatarUrl,
        defaultVpaId: entity.defaultVpaId,
        createdAt: entity.createdAt,
      );
}
