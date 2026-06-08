import 'package:equatable/equatable.dart';

enum SettlementMethod { upi, cash, bankTransfer, other }
enum SettlementStatus { initiated, confirmed, disputed, cancelled }

class SettlementEntity extends Equatable {
  const SettlementEntity({
    required this.id,
    required this.groupId,
    required this.payerId,
    required this.payerName,
    required this.payeeId,
    required this.payeeName,
    this.payeeVpa,
    required this.amountPaise,
    required this.method,
    required this.status,
    this.upiRef,
    this.notes,
    required this.initiatedAt,
    this.confirmedAt,
    this.autoConfirmAt,
  });

  final String id;
  final String groupId;
  final String payerId;
  final String payerName;
  final String payeeId;
  final String payeeName;
  final String? payeeVpa;
  final int amountPaise;
  final SettlementMethod method;
  final SettlementStatus status;
  final String? upiRef;
  final String? notes;
  final DateTime initiatedAt;
  final DateTime? confirmedAt;
  final DateTime? autoConfirmAt;

  bool get isPending => status == SettlementStatus.initiated;
  bool get isConfirmed => status == SettlementStatus.confirmed;
  bool get isDisputed => status == SettlementStatus.disputed;

  @override
  List<Object?> get props => [id, payerId, payeeId, amountPaise, status];
}
