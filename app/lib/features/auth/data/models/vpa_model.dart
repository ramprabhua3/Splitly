import '../../domain/entities/vpa_entity.dart';

class VpaModel extends VpaEntity {
  const VpaModel({
    required super.id,
    required super.userId,
    required super.vpa,
    super.label,
    required super.isDefault,
    required super.verified,
  });

  factory VpaModel.fromJson(Map<String, dynamic> json) => VpaModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        vpa: json['vpa'] as String,
        label: json['label'] as String?,
        isDefault: json['is_default'] as bool? ?? false,
        verified: json['verified'] as bool? ?? false,
      );

  Map<String, dynamic> toInsertJson({required String userId}) => {
        'user_id': userId,
        'vpa': vpa,
        'label': label,
        'is_default': isDefault,
      };
}
