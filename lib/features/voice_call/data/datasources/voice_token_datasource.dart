// lib/features/voice_call/data/datasources/voice_token_datasource.dart
import 'package:dio/dio.dart';
import 'package:twilio_feature_app/core/constants/api_endpoints.dart';
import 'package:twilio_feature_app/core/errors/error_handler.dart';
import 'package:twilio_feature_app/services/network/dio_client.dart';

abstract class VoiceTokenDataSource {
  Future<String> getVoiceToken({required String identity});
}

class VoiceTokenDataSourceImpl implements VoiceTokenDataSource {
  final DioClient _dioClient;

  const VoiceTokenDataSourceImpl(this._dioClient);

  @override
  Future<String> getVoiceToken({required String identity}) async {
    try {
      final response = await _dioClient.post<Map<String, dynamic>>(
        ApiEndpoints.voiceToken,
        data: {'identity': identity},
      );
      return response.data!['token'] as String;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioException(e);
    }
  }
}

