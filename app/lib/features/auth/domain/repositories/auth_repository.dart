import 'dart:io';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../entities/vpa_entity.dart';

abstract interface class AuthRepository {
  // OTP flow
  Future<Either<Failure, void>> requestOtp(String phone);
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String token,
  });
  Future<Either<Failure, void>> logout();

  // Current user
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  // Profile
  Future<Either<Failure, UserEntity>> updateProfile({
    required String userId,
    String? displayName,
    File? avatarFile,
  });

  // VPA management
  Future<Either<Failure, List<VpaEntity>>> getVpas(String userId);
  Future<Either<Failure, VpaEntity>> addVpa({
    required String userId,
    required String vpa,
    String? label,
    bool isDefault = false,
  });
  Future<Either<Failure, void>> deleteVpa(String vpaId);
  Future<Either<Failure, void>> setDefaultVpa({
    required String userId,
    required String vpaId,
  });
}
