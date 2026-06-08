import 'package:equatable/equatable.dart';

class VpaEntity extends Equatable {
  const VpaEntity({
    required this.id,
    required this.userId,
    required this.vpa,
    this.label,
    required this.isDefault,
    required this.verified,
  });

  final String id;
  final String userId;
  final String vpa;
  final String? label;
  final bool isDefault;
  final bool verified;

  @override
  List<Object?> get props => [id, userId, vpa, isDefault];
}
