import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../datasources/expenses_remote_datasource.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  const ExpensesRepositoryImpl(this._remote);
  final ExpensesRemoteDataSource _remote;

  @override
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
  }) async {
    try {
      final expense = await _remote.addExpense(
        groupId: groupId,
        title: title,
        amountPaise: amountPaise,
        paidById: paidById,
        category: category,
        expenseDate: expenseDate,
        splitMethod: splitMethod,
        splits: splits,
        notes: notes,
      );
      return Right(expense);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<ExpenseEntity>>> getExpenses({
    required String groupId,
    int limit = 20,
    int offset = 0,
    ExpenseCategory? category,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    try {
      final list = await _remote.getExpenses(
        groupId: groupId,
        limit: limit,
        offset: offset,
        category: category,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
      return Right(list);
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, ExpenseEntity>> getExpense(String expenseId) async {
    try {
      return Right(await _remote.getExpense(expenseId));
    } on NotFoundException {
      return const Left(NotFoundFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, ExpenseEntity>> updateExpense({
    required String expenseId,
    String? title,
    int? amountPaise,
    List<Map<String, dynamic>>? splits,
    String? notes,
    ExpenseCategory? category,
  }) async =>
      const Left(ServerFailure(message: 'Not yet implemented'));

  @override
  Future<Either<Failure, void>> deleteExpense(String expenseId) async {
    try {
      await _remote.deleteExpense(expenseId);
      return const Right(null);
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Stream<List<ExpenseEntity>> watchExpenses(String groupId) =>
      _remote.watchExpenses(groupId);
}
