// lib/features/auth/data/datasources/auth_remote_datasource.dart
import 'package:dio/dio.dart';
import 'package:twilio_feature_app/core/constants/api_endpoints.dart';
import 'package:twilio_feature_app/core/errors/error_handler.dart';
import 'package:twilio_feature_app/models/auth_model.dart';
import 'package:twilio_feature_app/services/network/dio_client.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login(LoginRequestModel request);
  Future<AuthResponseModel> register(RegisterRequestModel request);
  Future<void> logout();
  Future<AuthResponseModel> refreshToken(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _dioClient;

  const AuthRemoteDataSourceImpl(this._dioClient);

  @override
  Future<AuthResponseModel> login(LoginRequestModel request) async {
    try {
      final response = await _dioClient.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: request.toJson(),
      );
      return AuthResponseModel.fromJson(response.data!);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioException(e);
    }
  }

  @override
  Future<AuthResponseModel> register(RegisterRequestModel request) async {
    try {
      final response = await _dioClient.post<Map<String, dynamic>>(
        ApiEndpoints.register,
        data: request.toJson(),
      );
      return AuthResponseModel.fromJson(response.data!);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioException(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dioClient.post<void>(ApiEndpoints.logout);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioException(e);
    }
  }

  @override
  Future<AuthResponseModel> refreshToken(String refreshToken) async {
    try {
      final response = await _dioClient.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );
      return AuthResponseModel.fromJson(response.data!);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioException(e);
    }
  }
}

