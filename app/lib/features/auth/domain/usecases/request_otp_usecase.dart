import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class RequestOtpUseCase {
  const RequestOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<Either<Failure, void>> call(String phone) =>
      _repository.requestOtp(phone);
}
