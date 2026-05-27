// lib/features/auth/presentation/providers/auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twilio_feature_app/core/utils/app_logger.dart';
import 'package:twilio_feature_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:twilio_feature_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:twilio_feature_app/features/auth/domain/entities/auth_state_entity.dart';
import 'package:twilio_feature_app/services/network/dio_client.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(dioClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

final authStateProvider =
    AsyncNotifierProvider<AuthNotifier, AuthStateEntity>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<AuthStateEntity> {
  @override
  Future<AuthStateEntity> build() async {
    AppLogger.info('[AuthNotifier] Initializing...');
    final repo = ref.read(authRepositoryProvider);
    final session = await repo.restoreSession();
    return session ?? const AuthStateEntity.unauthenticated();
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.login(email: email, password: password);
    });
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.register(
        email: email,
        password: password,
        name: name,
        phoneNumber: phoneNumber,
      );
    });
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = const AsyncData(AuthStateEntity.unauthenticated());
  }
}

