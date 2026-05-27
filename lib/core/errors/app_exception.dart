// lib/core/errors/app_exception.dart

/// Base application exception
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic data;

  const AppException({
    required this.message,
    this.code,
    this.data,
  });

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

/// Network-level failure
class NetworkException extends AppException {
  const NetworkException({super.message = 'Network error occurred', super.code, super.data});
}

/// HTTP error from API (4xx, 5xx)
class ApiException extends AppException {
  final int? statusCode;

  const ApiException({
    required super.message,
    this.statusCode,
    super.code,
    super.data,
  });

  @override
  String toString() => 'ApiException(status: $statusCode, code: $code, message: $message)';
}

/// Auth related errors
class AuthException extends AppException {
  const AuthException({required super.message, super.code, super.data});
}

/// Token missing or expired
class UnauthorizedException extends AuthException {
  const UnauthorizedException({super.message = 'Unauthorized. Please login again.'});
}

/// Timeout errors
class TimeoutException extends NetworkException {
  const TimeoutException({super.message = 'Request timed out. Please try again.'});
}

/// Cache / local storage errors
class CacheException extends AppException {
  const CacheException({required super.message, super.code});
}

/// Twilio-specific errors
class TwilioAppException extends AppException {
  const TwilioAppException({required super.message, super.code, super.data});
}

