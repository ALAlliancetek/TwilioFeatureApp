// lib/core/utils/app_logger.dart
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Singleton app logger combining Logger + Talker
class AppLogger {
  AppLogger._();

  static final Talker _talker = TalkerFlutter.init(
    settings: TalkerSettings(
      enabled: true,
      useConsoleLogs: kDebugMode,
    ),
  );

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
    level: kDebugMode ? Level.trace : Level.warning,
    output: kDebugMode ? ConsoleOutput() : null,
  );

  static Talker get talker => _talker;

  static void debug(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.d(message, error: error, stackTrace: stackTrace);
    _talker.debug(message);
  }

  static void info(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.i(message, error: error, stackTrace: stackTrace);
    _talker.info(message);
  }

  static void warning(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.w(message, error: error, stackTrace: stackTrace);
    _talker.warning(message);
  }

  static void error(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
    _talker.handle(error ?? Exception(message), stackTrace, message);
  }

  static void critical(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.f(message, error: error, stackTrace: stackTrace);
    _talker.critical(message, error, stackTrace);
  }
}

