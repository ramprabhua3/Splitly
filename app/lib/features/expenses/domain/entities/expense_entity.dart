import 'package:equatable/equatable.dart';

enum ExpenseCategory {
  food, travel, rent, utilities, entertainment,
  groceries, healthcare, shopping, subscriptions, other
}

enum SplitMethod { equal, exact, percentage, shares }

class ExpenseEntity extends Equatable {
  const ExpenseEntity({
    required this.id,
    required this.groupId,
    required this.paidById,
    required this.paidByName,
    required this.title,
    required this.amountPaise,
    required this.category,
    required this.expenseDate,
    required this.splitMethod,
    this.notes,
    this.isOcrScanned = false,
    this.hasAttachment = false,
    required this.createdAt,
    this.mySharePaise = 0,
    this.splits = const [],
  });

  final String id;
  final String groupId;
  final String paidById;
  final String paidByName;
  final String title;
  final int amountPaise;
  final ExpenseCategory category;
  final DateTime expenseDate;
  final SplitMethod splitMethod;
  final String? notes;
  final bool isOcrScanned;
  final bool hasAttachment;
  final DateTime createdAt;
  final int mySharePaise;
  final List<ExpenseSplitEntity> splits;

  @override
  List<Object?> get props => [id, groupId, amountPaise, title];
}

class ExpenseSplitEntity extends Equatable {
  const ExpenseSplitEntity({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    required this.owedAmountPaise,
    required this.paidAmountPaise,
    this.settledAt,
  });

  final String userId;
  final String displayName;
  final String? avatarUrl;
  final int owedAmountPaise;
  final int paidAmountPaise;
  final DateTime? settledAt;

  bool get isSettled => settledAt != null;
  int get netPaise => paidAmountPaise - owedAmountPaise;

  @override
  List<Object?> get props => [userId, owedAmountPaise];
}
