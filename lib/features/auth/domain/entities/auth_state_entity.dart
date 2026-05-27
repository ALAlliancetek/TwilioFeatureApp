// lib/features/auth/domain/entities/auth_state_entity.dart
import 'package:twilio_feature_app/models/user_model.dart';

class AuthStateEntity {
  final UserModel? user;
  final bool isAuthenticated;
  final String? accessToken;

  const AuthStateEntity({
    this.user,
    this.isAuthenticated = false,
    this.accessToken,
  });

  const AuthStateEntity.authenticated({
    required UserModel user,
    required String accessToken,
  }) : this(user: user, isAuthenticated: true, accessToken: accessToken);

  const AuthStateEntity.unauthenticated() : this();

  AuthStateEntity copyWith({
    UserModel? user,
    bool? isAuthenticated,
    String? accessToken,
  }) =>
      AuthStateEntity(
        user: user ?? this.user,
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        accessToken: accessToken ?? this.accessToken,
      );
}

