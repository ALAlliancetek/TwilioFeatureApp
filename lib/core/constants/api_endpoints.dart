// lib/core/constants/api_endpoints.dart
class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';

  // Twilio Tokens
  static const String videoToken = '/twilio/video-token';
  static const String voiceToken = '/twilio/voice-token';

  // Calls
  static const String callHistory = '/calls/history';
  static const String callDetails = '/calls/{id}';

  // Users
  static const String userProfile = '/users/profile';
  static const String searchUsers = '/users/search';

  // Notifications
  static const String registerFcm = '/notifications/register';
  static const String unregisterFcm = '/notifications/unregister';
}

