// lib/utils/permission_handler_util.dart
import 'package:permission_handler/permission_handler.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';

class PermissionHandlerUtil {
  PermissionHandlerUtil._();

  static Future<bool> requestCameraAndMicrophone() async {
    final statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    final allGranted = statuses.values.every((s) => s.isGranted);
    AppLogger.info('[Permissions] Camera+Mic granted: $allGranted');
    return allGranted;
  }

  static Future<bool> requestMicrophone() async {
    final status = await Permission.microphone.request();
    AppLogger.info('[Permissions] Microphone granted: ${status.isGranted}');
    return status.isGranted;
  }

  static Future<bool> requestNotification() async {
    final status = await Permission.notification.request();
    AppLogger.info('[Permissions] Notification granted: ${status.isGranted}');
    return status.isGranted;
  }

  static Future<void> openSettings() => openAppSettings();

  static Future<bool> isCameraGranted() =>
      Permission.camera.isGranted;

  static Future<bool> isMicrophoneGranted() =>
      Permission.microphone.isGranted;
}

