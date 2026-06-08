import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

final class ServerFailure extends Failure {
  const ServerFailure({required String message, this.code, this.statusCode}) : super(message);
  final String? code;
  final int? statusCode;

  @override
  List<Object?> get props => [message, code, statusCode];
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed.']);
}

final class OtpFailure extends Failure {
  const OtpFailure([super.message = 'Invalid or expired OTP.']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Resource not found.']);
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'Permission denied.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});
  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [message, fieldErrors];
}

final class OcrFailure extends Failure {
  const OcrFailure({required String message, required this.confidence}) : super(message);
  final double confidence;

  bool get isUnusable => confidence < 0.40;

  @override
  List<Object?> get props => [message, confidence];
}

final class UpiFailure extends Failure {
  const UpiFailure([super.message = 'Could not launch UPI app.']);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local cache error.']);
}
