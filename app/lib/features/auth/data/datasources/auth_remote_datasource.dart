import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';
import '../models/vpa_model.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._client);
  final SupabaseClient _client;

  Future<void> requestOtp(String phone) async {
    try {
      await _client.auth.signInWithOtp(phone: phone);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    }
  }

  Future<UserModel> verifyOtp({
    required String phone,
    required String token,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.sms,
      );
      final uid = response.user?.id;
      if (uid == null) throw const AuthException('Verification succeeded but no user returned.');
      return _fetchOrCreateUser(uid, phone);
    } on AuthException catch (e) {
      throw OtpException(e.message);
    }
  }

  Future<UserModel> _fetchOrCreateUser(String uid, String phone) async {
    final rows = await _client
        .from(SupabaseConstants.usersTable)
        .select()
        .eq('id', uid)
        .maybeSingle();

    if (rows != null) return UserModel.fromJson(rows);

    // New user — row created by DB trigger, fetch again after brief delay
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final newRow = await _client
        .from(SupabaseConstants.usersTable)
        .select()
        .eq('id', uid)
        .single();
    return UserModel.fromJson(newRow);
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  Future<UserModel?> getCurrentUser() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    final row = await _client
        .from(SupabaseConstants.usersTable)
        .select()
        .eq('id', uid)
        .maybeSingle();
    return row == null ? null : UserModel.fromJson(row);
  }

  Future<UserModel> updateProfile({
    required String userId,
    String? displayName,
    String? avatarUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (displayName != null) updates['display_name'] = displayName;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    updates['updated_at'] = DateTime.now().toIso8601String();

    final row = await _client
        .from(SupabaseConstants.usersTable)
        .update(updates)
        .eq('id', userId)
        .select()
        .single();
    return UserModel.fromJson(row);
  }

  Future<String> uploadAvatar({required String userId, required File file}) async {
    final ext = file.path.split('.').last;
    final path = '$userId/avatar.$ext';
    await _client.storage.from('avatars').upload(
          path,
          file,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  Future<List<VpaModel>> getVpas(String userId) async {
    final rows = await _client
        .from(SupabaseConstants.vpasTable)
        .select()
        .eq('user_id', userId)
        .isFilter('deleted_at', null);
    return rows.map((r) => VpaModel.fromJson(r)).toList();
  }

  Future<VpaModel> addVpa({
    required String userId,
    required String vpa,
    String? label,
    bool isDefault = false,
  }) async {
    if (isDefault) {
      // Clear existing default
      await _client
          .from(SupabaseConstants.vpasTable)
          .update({'is_default': false})
          .eq('user_id', userId);
    }
    final row = await _client
        .from(SupabaseConstants.vpasTable)
        .insert({'user_id': userId, 'vpa': vpa, 'label': label, 'is_default': isDefault})
        .select()
        .single();
    return VpaModel.fromJson(row);
  }

  Future<void> deleteVpa(String vpaId) async {
    await _client
        .from(SupabaseConstants.vpasTable)
        .update({'deleted_at': DateTime.now().toIso8601String()})
        .eq('id', vpaId);
  }

  Future<void> setDefaultVpa({
    required String userId,
    required String vpaId,
  }) async {
    await _client
        .from(SupabaseConstants.vpasTable)
        .update({'is_default': false})
        .eq('user_id', userId);
    await _client
        .from(SupabaseConstants.vpasTable)
        .update({'is_default': true})
        .eq('id', vpaId);
    await _client
        .from(SupabaseConstants.usersTable)
        .update({'default_vpa_id': vpaId})
        .eq('id', userId);
  }
}
