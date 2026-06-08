import 'package:equatable/equatable.dart';

enum NotificationType {
  expenseAdded, expenseUpdated,
  settlementInitiated, settlementConfirmed, settlementDisputed,
  paymentReminder, groupInvite, general,
}

class NotificationEntity extends Equatable {
  const NotificationEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.deepLink,
    this.entityId,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String? deepLink;
  final String? entityId;
  final bool isRead;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, isRead];
}
