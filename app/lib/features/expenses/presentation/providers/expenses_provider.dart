import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../data/datasources/expenses_remote_datasource.dart';
import '../../data/repositories/expenses_repository_impl.dart';
import '../../domain/entities/expense_entity.dart';

final _expensesDsProvider = Provider(
    (ref) => ExpensesRemoteDataSource(ref.watch(supabaseClientProvider)));

final expensesRepoProvider = Provider(
    (ref) => ExpensesRepositoryImpl(ref.watch(_expensesDsProvider)));

final groupExpensesProvider =
    FutureProvider.family<List<ExpenseEntity>, String>((ref, groupId) async {
  final result = await ref.watch(expensesRepoProvider).getExpenses(groupId: groupId);
  return result.fold((_) => [], (e) => e);
});

final expenseDetailProvider =
    FutureProvider.family<ExpenseEntity?, String>((ref, expenseId) async {
  final result = await ref.watch(expensesRepoProvider).getExpense(expenseId);
  return result.fold((_) => null, (e) => e);
});
