import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/expense_entity.dart';

abstract interface class ExpensesRepository {
  Future<Either<Failure, ExpenseEntity>> addExpense({
    required String groupId,
    required String title,
    required int amountPaise,
    required String paidById,
    required ExpenseCategory category,
    required DateTime expenseDate,
    required SplitMethod splitMethod,
    required List<Map<String, dynamic>> splits,
    String? notes,
  });

  Future<Either<Failure, List<ExpenseEntity>>> getExpenses({
    required String groupId,
    int limit = 20,
    int offset = 0,
    ExpenseCategory? category,
    DateTime? dateFrom,
    DateTime? dateTo,
  });

  Future<Either<Failure, ExpenseEntity>> getExpense(String expenseId);

  Future<Either<Failure, ExpenseEntity>> updateExpense({
    required String expenseId,
    String? title,
    int? amountPaise,
    List<Map<String, dynamic>>? splits,
    String? notes,
    ExpenseCategory? category,
  });

  Future<Either<Failure, void>> deleteExpense(String expenseId);

  Stream<List<ExpenseEntity>> watchExpenses(String groupId);
}
