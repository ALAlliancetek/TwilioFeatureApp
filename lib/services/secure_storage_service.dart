// lib/services/secure_storage_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:twilio_feature_app/core/errors/app_exception.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';

class SecureStorageService {
  SecureStorageService._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static Future<void> write({required String key, required String value}) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e, st) {
      AppLogger.error('SecureStorage write failed for key: $key', error: e, stackTrace: st);
      throw CacheException(message: 'Failed to save data securely');
    }
  }

  static Future<String?> read({required String key}) async {
    try {
      return await _storage.read(key: key);
    } catch (e, st) {
      AppLogger.error('SecureStorage read failed for key: $key', error: e, stackTrace: st);
      throw CacheException(message: 'Failed to read data securely');
    }
  }

  static Future<void> delete({required String key}) async {
    try {
      await _storage.delete(key: key);
    } catch (e, st) {
      AppLogger.error('SecureStorage delete failed for key: $key', error: e, stackTrace: st);
      throw CacheException(message: 'Failed to delete data');
    }
  }

  static Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } catch (e, st) {
      AppLogger.error('SecureStorage deleteAll failed', error: e, stackTrace: st);
      throw CacheException(message: 'Failed to clear secure storage');
    }
  }

  static Future<bool> containsKey({required String key}) async {
    try {
      return await _storage.containsKey(key: key);
    } catch (_) {
      return false;
    }
  }
}

