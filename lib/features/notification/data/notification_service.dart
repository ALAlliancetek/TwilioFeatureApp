// lib/features/notification/data/notification_service.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_feature_app/core/constants/api_endpoints.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';
import 'package:twilio_feature_app/services/firebase_service.dart';
import 'package:twilio_feature_app/services/network/dio_client.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    ref.read(firebaseServiceProvider),
    ref.read(dioClientProvider),
  );
});

class NotificationService {
  final FirebaseService _firebaseService;
  final DioClient _dioClient;

  NotificationService(this._firebaseService, this._dioClient);

  Future<void> initialize() async {
    await _firebaseService.initialize();

    // Listen for token refresh and re-register
    _firebaseService.onTokenRefresh.listen((token) async {
      AppLogger.info('[Notifications] FCM token refreshed');
      await registerDeviceToken(token);
    });
  }

  Future<void> registerDeviceToken(String token) async {
    try {
      AppLogger.info('[Notifications] Registering FCM token');
      await _dioClient.post<void>(
        ApiEndpoints.registerFcm,
        data: {'fcm_token': token, 'platform': _platform()},
      );
    } catch (e, st) {
      AppLogger.error('[Notifications] Failed to register token', error: e, stackTrace: st);
    }
  }

  Future<void> unregisterDeviceToken() async {
    try {
      final token = await _firebaseService.getFcmToken();
      if (token == null) return;
      await _dioClient.post<void>(
        ApiEndpoints.unregisterFcm,
        data: {'fcm_token': token},
      );
    } catch (e, st) {
      AppLogger.error('[Notifications] Failed to unregister token', error: e, stackTrace: st);
    }
  }

  String _platform() {
    // Returns platform identifier for server-side routing
    return 'flutter';
  }
}

