import 'package:equatable/equatable.dart';

// Represents a simplified debt edge in the group debt graph.
class DebtEntity extends Equatable {
  const DebtEntity({
    required this.debtorId,
    required this.debtorName,
    required this.creditorId,
    required this.creditorName,
    required this.amountPaise,
    this.creditorVpa,
  });

  final String debtorId;
  final String debtorName;
  final String creditorId;
  final String creditorName;
  final int amountPaise;
  final String? creditorVpa;

  @override
  List<Object?> get props => [debtorId, creditorId, amountPaise];
}
