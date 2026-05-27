// lib/features/auth/data/repositories/auth_repository_impl.dart
import 'package:twilio_feature_app/core/constants/storage_keys.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';
import 'package:twilio_feature_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:twilio_feature_app/features/auth/domain/entities/auth_state_entity.dart';
import 'package:twilio_feature_app/models/auth_model.dart';
import 'package:twilio_feature_app/services/secure_storage_service.dart';

abstract class AuthRepository {
  Future<AuthStateEntity> login({required String email, required String password});
  Future<AuthStateEntity> register({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
  });
  Future<void> logout();
  Future<AuthStateEntity?> restoreSession();
}

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  const AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<AuthStateEntity> login({required String email, required String password}) async {
    AppLogger.info('[AuthRepo] Logging in: $email');
    final response = await _remoteDataSource.login(
      LoginRequestModel(email: email, password: password),
    );
    await _persistTokens(response);
    return AuthStateEntity.authenticated(
      user: response.user,
      accessToken: response.accessToken,
    );
  }

  @override
  Future<AuthStateEntity> register({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
  }) async {
    AppLogger.info('[AuthRepo] Registering: $email');
    final response = await _remoteDataSource.register(
      RegisterRequestModel(email: email, password: password, name: name, phoneNumber: phoneNumber),
    );
    await _persistTokens(response);
    return AuthStateEntity.authenticated(
      user: response.user,
      accessToken: response.accessToken,
    );
  }

  @override
  Future<void> logout() async {
    AppLogger.info('[AuthRepo] Logging out');
    try {
      await _remoteDataSource.logout();
    } catch (_) {
      // Ignore API errors on logout
    } finally {
      await SecureStorageService.deleteAll();
    }
  }

  @override
  Future<AuthStateEntity?> restoreSession() async {
    AppLogger.info('[AuthRepo] Restoring session');
    final token = await SecureStorageService.read(key: StorageKeys.accessToken);
    if (token == null) return null;

    // Validate token is still valid; for now return basic state
    final userId = await SecureStorageService.read(key: StorageKeys.userId);
    if (userId == null) return null;

    return AuthStateEntity(isAuthenticated: true, accessToken: token);
  }

  Future<void> _persistTokens(AuthResponseModel response) async {
    await Future.wait([
      SecureStorageService.write(key: StorageKeys.accessToken, value: response.accessToken),
      SecureStorageService.write(key: StorageKeys.refreshToken, value: response.refreshToken),
      SecureStorageService.write(key: StorageKeys.userId, value: response.user.id),
      SecureStorageService.write(key: StorageKeys.userEmail, value: response.user.email),
    ]);
  }
}

