// lib/config/app_config.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application environment flavors
enum AppFlavor { development, staging, production }

/// Centralized app configuration loaded from .env
class AppConfig {
  AppConfig._();

  static AppFlavor _flavor = AppFlavor.development;

  static void setFlavor(AppFlavor flavor) => _flavor = flavor;

  static AppFlavor get flavor => _flavor;
  static bool get isDevelopment => _flavor == AppFlavor.development;
  static bool get isStaging => _flavor == AppFlavor.staging;
  static bool get isProduction => _flavor == AppFlavor.production;

  static String get appEnv => dotenv.env['APP_ENV'] ?? 'development';
  static String get appName => dotenv.env['APP_NAME'] ?? 'Twilio Feature App';
  static String get baseUrl => dotenv.env['APP_BASE_URL'] ?? 'https://api.yourbackend.com/v1';

  static String get twilioAccountSid => dotenv.env['TWILIO_ACCOUNT_SID'] ?? '';
  static String get twilioAuthToken => dotenv.env['TWILIO_AUTH_TOKEN'] ?? '';
  static String get twilioApiKey => dotenv.env['TWILIO_API_KEY'] ?? '';
  static String get twilioApiSecret => dotenv.env['TWILIO_API_SECRET'] ?? '';
  static String get twilioPushCredentialSid => dotenv.env['TWILIO_PUSH_CREDENTIAL_SID'] ?? '';

  static bool get enableAnalytics => (dotenv.env['ENABLE_ANALYTICS'] ?? 'false') == 'true';
  static bool get enableCrashlytics => (dotenv.env['ENABLE_CRASHLYTICS'] ?? 'false') == 'true';

  static Future<void> initialize({AppFlavor flavor = AppFlavor.development}) async {
    _flavor = flavor;
    final envFile = switch (flavor) {
      AppFlavor.development => '.env',
      AppFlavor.staging => '.env.staging',
      AppFlavor.production => '.env.production',
    };
    // Fall back to .env if flavor-specific file doesn't exist
    try {
      await dotenv.load(fileName: envFile);
    } catch (_) {
      await dotenv.load(fileName: '.env');
    }
  }
}

