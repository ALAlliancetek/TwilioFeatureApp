// lib/core/errors/error_handler.dart
import 'package:dio/dio.dart';
import 'package:twilio_feature_app/core/errors/app_exception.dart';
import 'package:twilio_feature_app/core/errors/failure.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';

class ErrorHandler {
  ErrorHandler._();

  static AppException handleDioException(DioException e) {
    AppLogger.error('DioException: ${e.type}', error: e, stackTrace: e.stackTrace);
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = _extractApiMessage(e.response);
        if (statusCode == 401) {
          return UnauthorizedException(message: message);
        }
        return ApiException(message: message, statusCode: statusCode);
      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection');
      default:
        return NetworkException(message: e.message ?? 'Network error');
    }
  }

  static String _extractApiMessage(Response<dynamic>? response) {
    try {
      final data = response?.data;
      if (data is Map<String, dynamic>) {
        return data['message']?.toString() ??
            data['error']?.toString() ??
            'Something went wrong';
      }
    } catch (_) {}
    return 'Something went wrong';
  }

  static Failure toFailure(AppException e) {
    if (e is NetworkException || e is TimeoutException) {
      return NetworkFailure(message: e.message);
    } else if (e is ApiException) {
      return ApiFailure(message: e.message, statusCode: e.statusCode);
    } else if (e is AuthException || e is UnauthorizedException) {
      return AuthFailure(message: e.message);
    } else if (e is TwilioAppException) {
      return TwilioFailure(message: e.message);
    } else if (e is CacheException) {
      return CacheFailure(message: e.message);
    }
    return UnknownFailure(message: e.message);
  }
}

