import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.phone,
    required this.displayName,
    this.avatarUrl,
    this.defaultVpaId,
    required this.createdAt,
  });

  final String id;
  final String phone;
  final String displayName;
  final String? avatarUrl;
  final String? defaultVpaId;
  final DateTime createdAt;

  bool get isProfileComplete => displayName.isNotEmpty && displayName != 'New User';

  UserEntity copyWith({
    String? displayName,
    String? avatarUrl,
    String? defaultVpaId,
  }) =>
      UserEntity(
        id: id,
        phone: phone,
        displayName: displayName ?? this.displayName,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        defaultVpaId: defaultVpaId ?? this.defaultVpaId,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [id, phone, displayName, avatarUrl, defaultVpaId];
}
