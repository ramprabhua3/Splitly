import '../../domain/entities/settlement_entity.dart';

class SettlementModel extends SettlementEntity {
  const SettlementModel({
    required super.id,
    required super.groupId,
    required super.payerId,
    required super.payerName,
    required super.payeeId,
    required super.payeeName,
    super.payeeVpa,
    required super.amountPaise,
    required super.method,
    required super.status,
    super.upiRef,
    super.notes,
    required super.initiatedAt,
    super.confirmedAt,
    super.autoConfirmAt,
  });

  factory SettlementModel.fromJson(Map<String, dynamic> json) => SettlementModel(
        id: json['id'] as String,
        groupId: json['group_id'] as String,
        payerId: json['payer_id'] as String,
        payerName: (json['payer'] as Map?)?['display_name'] as String? ?? 'Unknown',
        payeeId: json['payee_id'] as String,
        payeeName: (json['payee'] as Map?)?['display_name'] as String? ?? 'Unknown',
        payeeVpa: json['payee_vpa'] as String?,
        amountPaise: json['amount'] as int,
        method: SettlementMethod.values.firstWhere(
          (m) => m.name == (json['method'] as String).replaceAll('_', ''),
          orElse: () => SettlementMethod.upi,
        ),
        status: SettlementStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => SettlementStatus.initiated,
        ),
        upiRef: json['upi_ref'] as String?,
        notes: json['notes'] as String?,
        initiatedAt: DateTime.parse(json['initiated_at'] as String),
        confirmedAt: json['confirmed_at'] == null
            ? null
            : DateTime.parse(json['confirmed_at'] as String),
        autoConfirmAt: json['auto_confirm_at'] == null
            ? null
            : DateTime.parse(json['auto_confirm_at'] as String),
      );
}
