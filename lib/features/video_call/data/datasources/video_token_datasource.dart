// lib/features/video_call/data/datasources/video_token_datasource.dart
import 'package:dio/dio.dart';
import 'package:twilio_feature_app/core/constants/api_endpoints.dart';
import 'package:twilio_feature_app/core/errors/error_handler.dart';
import 'package:twilio_feature_app/services/network/dio_client.dart';

abstract class VideoTokenDataSource {
  Future<String> getVideoToken({required String roomName, required String identity});
}

class VideoTokenDataSourceImpl implements VideoTokenDataSource {
  final DioClient _dioClient;

  const VideoTokenDataSourceImpl(this._dioClient);

  @override
  Future<String> getVideoToken({
    required String roomName,
    required String identity,
  }) async {
    try {
      final response = await _dioClient.post<Map<String, dynamic>>(
        ApiEndpoints.videoToken,
        data: {'room_name': roomName, 'identity': identity},
      );
      return response.data!['token'] as String;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioException(e);
    }
  }
}

