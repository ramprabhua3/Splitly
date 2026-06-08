import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/expense_entity.dart';
import '../models/expense_model.dart';

class ExpensesRemoteDataSource {
  const ExpensesRemoteDataSource(this._client);
  final SupabaseClient _client;

  Future<ExpenseModel> addExpense({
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
      final response = await _client.functions.invoke(
        SupabaseConstants.fnAddExpense,
        body: {
          'group_id': groupId,
          'title': title,
          'amount_paise': amountPaise,
          'paid_by': paidById,
          'category': category.name,
          'expense_date': expenseDate.toIso8601String().split('T').first,
          'split_method': splitMethod.name,
          'splits': splits,
          if (notes != null) 'notes': notes,
        },
      );
      return ExpenseModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ServerException(code: 'ADD_EXPENSE_FAILED', message: e.toString());
    }
  }

  Future<List<ExpenseModel>> getExpenses({
    required String groupId,
    int limit = 20,
    int offset = 0,
    ExpenseCategory? category,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    try {
      var query = _client
          .from(SupabaseConstants.expensesTable)
          .select('''
            *,
            expense_splits(user_id, owed_amount, paid_amount, settled_at),
            expense_attachments(id, type)
          ''')
          .eq('group_id', groupId)
          .isFilter('deleted_at', null)
          .order('expense_date', ascending: false)
          .range(offset, offset + limit - 1);

      if (category != null) {
        query = query.eq('category', category.name);
      }
      if (dateFrom != null) {
        query = query.gte('expense_date', dateFrom.toIso8601String().split('T').first);
      }
      if (dateTo != null) {
        query = query.lte('expense_date', dateTo.toIso8601String().split('T').first);
      }

      final rows = await query;
      return rows.map((r) => ExpenseModel.fromJson(r)).toList();
    } catch (e) {
      throw ServerException(code: 'GET_EXPENSES_FAILED', message: e.toString());
    }
  }

  Future<ExpenseModel> getExpense(String expenseId) async {
    try {
      final row = await _client
          .from(SupabaseConstants.expensesTable)
          .select('''
            *,
            expense_splits(
              user_id, owed_amount, paid_amount, settled_at,
              user:users(display_name, avatar_url)
            ),
            expense_attachments(id, type, storage_path)
          ''')
          .eq('id', expenseId)
          .single();
      return ExpenseModel.fromJson(row);
    } catch (e) {
      throw NotFoundException();
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    await _client
        .from(SupabaseConstants.expensesTable)
        .update({'deleted_at': DateTime.now().toIso8601String()})
        .eq('id', expenseId);
  }

  Stream<List<ExpenseModel>> watchExpenses(String groupId) {
    return _client
        .from(SupabaseConstants.expensesTable)
        .stream(primaryKey: ['id'])
        .eq('group_id', groupId)
        .map((rows) => rows
            .where((r) => r['deleted_at'] == null)
            .map((r) => ExpenseModel.fromJson(r))
            .toList());
  }
}
