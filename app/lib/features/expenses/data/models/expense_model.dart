import '../../domain/entities/expense_entity.dart';

class ExpenseModel extends ExpenseEntity {
  const ExpenseModel({
    required super.id,
    required super.groupId,
    required super.paidById,
    required super.paidByName,
    required super.title,
    required super.amountPaise,
    required super.category,
    required super.expenseDate,
    required super.splitMethod,
    super.notes,
    super.isOcrScanned,
    super.hasAttachment,
    required super.createdAt,
    super.mySharePaise,
    super.splits,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'] as String,
        groupId: json['group_id'] as String,
        paidById: json['paid_by'] as String,
        paidByName: (json['paid_by_user'] as Map?)?['display_name'] as String? ?? 'Unknown',
        title: json['title'] as String,
        amountPaise: json['amount'] as int,
        category: ExpenseCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => ExpenseCategory.other,
        ),
        expenseDate: DateTime.parse(json['expense_date'] as String),
        splitMethod: SplitMethod.values.firstWhere(
          (e) => e.name == json['split_method'],
          orElse: () => SplitMethod.equal,
        ),
        notes: json['notes'] as String?,
        isOcrScanned: json['is_ocr_scanned'] as bool? ?? false,
        hasAttachment: (json['expense_attachments'] as List?)?.isNotEmpty ?? false,
        createdAt: DateTime.parse(json['created_at'] as String),
        mySharePaise: json['my_share_paise'] as int? ?? 0,
        splits: (json['expense_splits'] as List?)
                ?.map((s) => ExpenseSplitModel.fromJson(s as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class ExpenseSplitModel extends ExpenseSplitEntity {
  const ExpenseSplitModel({
    required super.userId,
    required super.displayName,
    super.avatarUrl,
    required super.owedAmountPaise,
    required super.paidAmountPaise,
    super.settledAt,
  });

  factory ExpenseSplitModel.fromJson(Map<String, dynamic> json) =>
      ExpenseSplitModel(
        userId: json['user_id'] as String,
        displayName: (json['user'] as Map?)?['display_name'] as String? ?? 'Unknown',
        avatarUrl: (json['user'] as Map?)?['avatar_url'] as String?,
        owedAmountPaise: json['owed_amount'] as int,
        paidAmountPaise: json['paid_amount'] as int? ?? 0,
        settledAt: json['settled_at'] == null
            ? null
            : DateTime.parse(json['settled_at'] as String),
      );
}
