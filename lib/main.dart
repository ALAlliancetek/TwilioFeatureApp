import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_feature_app/app.dart';
import 'package:twilio_feature_app/config/app_config.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';

void main() => runWithFlavor(AppFlavor.development);

void mainDevelopment() => runWithFlavor(AppFlavor.development);
void mainStaging() => runWithFlavor(AppFlavor.staging);
void mainProduction() => runWithFlavor(AppFlavor.production);

void runWithFlavor(AppFlavor flavor) {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      await AppConfig.initialize(flavor: flavor);
      AppLogger.info('[App] Starting in ${flavor.name} mode');

      await Firebase.initializeApp();

      if (AppConfig.enableCrashlytics && !kDebugMode) {
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      } else {
        FlutterError.onError = (details) {
          AppLogger.error('[FlutterError]',
              error: details.exception, stackTrace: details.stack);
        };
      }

      runApp(
        ProviderScope(
          observers: [_RiverpodObserver()],
          child: const TwilioFeatureApp(),
        ),
      );
    },
    (error, stack) {
      AppLogger.critical('[Uncaught Error]', error: error, stackTrace: stack);
      if (AppConfig.enableCrashlytics && !kDebugMode) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      }
    },
  );
}

class _RiverpodObserver extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    if (kDebugMode) {
      AppLogger.debug(
        '[Riverpod] ${provider.name ?? provider.runtimeType}: $previousValue → $newValue',
      );
    }
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    AppLogger.error(
      '[Riverpod] ${provider.name ?? provider.runtimeType} failed',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
