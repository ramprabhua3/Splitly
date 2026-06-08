import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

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
    } catch (e) {
      throw AppAuthException(e.toString());
    }
  }

  Future<UserModel> verifyOtp({required String phone, required String token}) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.sms,
      );
      final uid = response.user?.id;
      if (uid == null) throw const AppAuthException('Verification succeeded but no user returned.');
      return _fetchOrCreateUser(uid, phone);
    } catch (e) {
      if (e is AppAuthException) rethrow;
      throw OtpException(e.toString());
    }
  }

  Future<UserModel> getUserById(String uid) async {
    final row = await _client.from(SupabaseConstants.usersTable).select().eq('id', uid).single();
    return UserModel.fromJson(row);
  }

  Future<UserModel> _fetchOrCreateUser(String uid, String phone) async {
    try {
      final row = await _client.from(SupabaseConstants.usersTable).select().eq('id', uid).single();
      return UserModel.fromJson(row);
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 500));
      final row = await _client.from(SupabaseConstants.usersTable).select().eq('id', uid).single();
      return UserModel.fromJson(row);
    }
  }

  Future<UserModel> updateProfile({
    required String userId,
    required String displayName,
    File? avatarFile,
  }) async {
    String? avatarUrl;
    if (avatarFile != null) {
      final path = 'avatars/$userId.jpg';
      await _client.storage.from('avatars').upload(path, avatarFile,
          fileOptions: const FileOptions(upsert: true));
      avatarUrl = _client.storage.from('avatars').getPublicUrl(path);
    }
    final updates = {
      'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
    final row = await _client
        .from(SupabaseConstants.usersTable)
        .update(updates)
        .eq('id', userId)
        .select()
        .single();
    return UserModel.fromJson(row);
  }

  Future<List<VpaModel>> getVpas(String userId) async {
    final rows = await _client
        .from(SupabaseConstants.vpasTable)
        .select()
        .eq('user_id', userId)
        .isFilter('deleted_at', null)
        .order('created_at');
    return rows.map((r) => VpaModel.fromJson(r)).toList();
  }

  Future<VpaModel> addVpa({
    required String userId,
    required String vpa,
    bool isDefault = false,
    String? label,
  }) async {
    if (isDefault) {
      await _client
          .from(SupabaseConstants.vpasTable)
          .update({'is_default': false})
          .eq('user_id', userId);
    }
    final row = await _client
        .from(SupabaseConstants.vpasTable)
        .insert({
          'user_id': userId,
          'vpa': vpa,
          if (label != null) 'label': label,
          'is_default': isDefault,
        })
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

  Future<void> setDefaultVpa({required String userId, required String vpaId}) async {
    await _client
        .from(SupabaseConstants.vpasTable)
        .update({'is_default': false})
        .eq('user_id', userId);
    await _client
        .from(SupabaseConstants.vpasTable)
        .update({'is_default': true})
        .eq('id', vpaId);
  }
}
