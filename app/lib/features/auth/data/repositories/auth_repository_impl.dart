import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/vpa_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Future<Either<Failure, void>> requestOtp(String phone) async {
    try {
      await _remote.requestOtp(phone);
      return const Right(null);
    } on AppAuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String token,
  }) async {
    try {
      final user = await _remote.verifyOtp(phone: phone, token: token);
      return Right(user);
    } on OtpException catch (e) {
      return Left(OtpFailure(e.message));
    } on AppAuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) return const Right(null);
      final user = await _remote.getUserById(uid);
      return Right(user);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String userId,
    String? displayName,
    File? avatarFile,
  }) async {
    try {
      final user = await _remote.updateProfile(
        userId: userId,
        displayName: displayName ?? '',
        avatarFile: avatarFile,
      );
      return Right(user);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<VpaEntity>>> getVpas(String userId) async {
    try {
      final vpas = await _remote.getVpas(userId);
      return Right(vpas);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, VpaEntity>> addVpa({
    required String userId,
    required String vpa,
    String? label,
    bool isDefault = false,
  }) async {
    try {
      final result = await _remote.addVpa(
        userId: userId,
        vpa: vpa,
        label: label,
        isDefault: isDefault,
      );
      return Right(result);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteVpa(String vpaId) async {
    try {
      await _remote.deleteVpa(vpaId);
      return const Right(null);
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> setDefaultVpa({
    required String userId,
    required String vpaId,
  }) async {
    try {
      await _remote.setDefaultVpa(userId: userId, vpaId: vpaId);
      return const Right(null);
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }
}
