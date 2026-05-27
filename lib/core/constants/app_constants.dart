// lib/core/constants/app_constants.dart
class AppConstants {
  AppConstants._();

  static const String appName = 'Twilio Feature App';
  static const String packageName = 'com.twilio.featureapp';
  static const int connectTimeoutMs = 30000;
  static const int receiveTimeoutMs = 30000;
  static const int sendTimeoutMs = 30000;
  static const int maxRetryAttempts = 3;
  static const Duration callRingingDuration = Duration(seconds: 60);
  static const Duration reconnectTimeout = Duration(seconds: 30);
}

