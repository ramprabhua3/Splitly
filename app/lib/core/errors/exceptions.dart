sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.']);
}

final class ServerException extends AppException {
  const ServerException({required this.code, required String message, this.statusCode})
      : super(message);
  final String code;
  final int? statusCode;
}

final class AppAuthException extends AppException {
  const AppAuthException([super.message = 'Authentication failed.']);
}

final class OtpException extends AppException {
  const OtpException([super.message = 'Invalid or expired OTP.']);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Resource not found.']);
}

final class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'You do not have permission for this action.']);
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {this.fieldErrors = const {}});
  final Map<String, String> fieldErrors;
}

final class OcrException extends AppException {
  const OcrException({required String message, required this.confidence}) : super(message);
  final double confidence;
}

final class UpiException extends AppException {
  const UpiException([super.message = 'Could not open UPI app. Please check a UPI app is installed.']);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'Local cache error.']);
}
