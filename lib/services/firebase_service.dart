// lib/services/firebase_service.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';

/// Background message handler — must be top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  AppLogger.info('[FCM Background] Message: ${message.messageId}');
}

final firebaseServiceProvider = Provider<FirebaseService>((ref) => FirebaseService._());

class FirebaseService {
  FirebaseService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    AppLogger.info('[FCM] Permission status: ${settings.authorizationStatus}');

    // Register background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Foreground message handler
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      AppLogger.info('[FCM Foreground] ${message.notification?.title}');
      _handleMessage(message);
    });

    // App opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      AppLogger.info('[FCM Opened] ${message.notification?.title}');
      _handleMessage(message);
    });

    // Check initial message (app launched from notification)
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      AppLogger.info('[FCM Initial] ${initialMessage.notification?.title}');
      _handleMessage(initialMessage);
    }
  }

  Future<String?> getFcmToken() async {
    try {
      final token = await _messaging.getToken();
      AppLogger.info('[FCM] Token: $token');
      return token;
    } catch (e, st) {
      AppLogger.error('[FCM] Failed to get token', error: e, stackTrace: st);
      return null;
    }
  }

  void _handleMessage(RemoteMessage message) {
    final data = message.data;
    final type = data['type'];
    AppLogger.debug('[FCM] Handling message type: $type, data: $data');
    // Route to appropriate handler based on type
    // e.g. incoming_video_call, incoming_voice_call
  }

  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;
}

