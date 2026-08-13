import 'package:dio/dio.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/core/network/api_client.dart';
import 'package:ocupa2_app/features/forum/data/models/forum_topic_detail_model.dart';
import 'package:ocupa2_app/features/forum/data/models/forum_topic_model.dart';

class ForumService {
  ForumService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<ForumTopicModel>> getTopics() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('forum/topics');

      return _extractList(response.data)
          .map(ForumTopicModel.fromJson)
          .where((topic) => topic.id.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> createTopic({
    required String title,
    required String description,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'forum/topics',
        data: {'title': title.trim(), 'description': description.trim()},
      );
      _ensureOk(response.data, 'No fue posible crear el tema.');
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<ForumTopicDetailModel> getTopic(String topicId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'forum/topics/$topicId',
      );

      return ForumTopicDetailModel.fromJson(_extractObject(response.data));
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> addComment({
    required String topicId,
    required String body,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'forum/topics/$topicId/comments',
        data: {'body': body.trim()},
      );
      _ensureOk(response.data, 'No fue posible publicar el comentario.');
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  List<Map<String, dynamic>> _extractList(Map<String, dynamic>? responseData) {
    if (responseData == null) {
      throw const ApiException('El servidor respondió sin datos.');
    }

    if (responseData['ok'] == false) {
      throw ApiException(
        responseData['error']?.toString() ?? 'No fue posible cargar el foro.',
      );
    }

    final data = responseData['data'];
    if (data is! List) {
      throw const ApiException('El formato recibido no es válido.');
    }

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  Map<String, dynamic> _extractObject(Map<String, dynamic>? responseData) {
    if (responseData == null) {
      throw const ApiException('El servidor respondió sin datos.');
    }

    if (responseData['ok'] == false) {
      throw ApiException(
        responseData['error']?.toString() ?? 'No fue posible cargar el tema.',
      );
    }

    final data = responseData['data'];
    if (data is! Map) {
      throw const ApiException('El formato recibido no es válido.');
    }

    return Map<String, dynamic>.from(data);
  }

  void _ensureOk(Map<String, dynamic>? responseData, String fallbackMessage) {
    if (responseData?['ok'] == false) {
      throw ApiException(responseData?['error']?.toString() ?? fallbackMessage);
    }
  }

  ApiException _toApiException(DioException error) {
    final responseData = error.response?.data;

    if (responseData is Map) {
      final map = Map<String, dynamic>.from(responseData);
      final message = map['error']?.toString() ?? map['message']?.toString();

      if (message != null && message.isNotEmpty) {
        return ApiException(message, statusCode: error.response?.statusCode);
      }
    }

    return switch (error.response?.statusCode) {
      401 => const ApiException(
        'Tu sesión venció. Cierra sesión e inicia nuevamente.',
        statusCode: 401,
      ),
      404 => const ApiException(
        'El tema ya no existe.',
        statusCode: 404,
      ),
      422 => const ApiException(
        'Revisa el título, la descripción o el comentario.',
        statusCode: 422,
      ),
      _ => ApiException(
        error.message ?? 'Ocurrió un error inesperado.',
        statusCode: error.response?.statusCode,
      ),
    };
  }
}
