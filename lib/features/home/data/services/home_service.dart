import 'package:dio/dio.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/core/network/api_client.dart';
import 'package:ocupa2_app/features/home/data/models/news_item.dart';
import 'package:ocupa2_app/features/home/data/models/video_model.dart';

class HomeService {
  HomeService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<NewsItem>> getNews({int limit = 12}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'news',
        queryParameters: {'limit': limit},
      );

      return _extractList(response.data)
          .map(NewsItem.fromJson)
          .where((item) => item.title.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<List<VideoModel>> getVideos() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('videos');

      final videos = _extractList(response.data)
          .map(VideoModel.fromJson)
          .where((video) => video.title.isNotEmpty)
          .toList();

      videos.sort((a, b) => a.order.compareTo(b.order));
      return List.unmodifiable(videos);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  List<Map<String, dynamic>> _extractList(Map<String, dynamic>? responseData) {
    if (responseData == null) {
      throw const ApiException('El servidor respondió sin datos.');
    }

    if (responseData['ok'] == false) {
      final message = responseData['error']?.toString();
      throw ApiException(
        message?.isNotEmpty == true
            ? message!
            : 'No fue posible cargar el contenido.',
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

  ApiException _toApiException(DioException error) {
    final responseData = error.response?.data;

    if (responseData is Map) {
      final map = Map<String, dynamic>.from(responseData);
      final serverMessage =
          map['error']?.toString() ?? map['message']?.toString();

      if (serverMessage != null && serverMessage.isNotEmpty) {
        return ApiException(
          serverMessage,
          statusCode: error.response?.statusCode,
        );
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        'La conexión tardó demasiado. Inténtalo nuevamente.',
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return const ApiException('No fue posible conectarse con el servidor.');
    }

    return ApiException(
      error.message ?? 'Ocurrió un error inesperado.',
      statusCode: error.response?.statusCode,
    );
  }
}
