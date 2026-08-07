import 'package:dio/dio.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/core/network/api_client.dart';
import 'package:ocupa2_app/features/offers/data/models/job_type_model.dart';
import 'package:ocupa2_app/features/offers/data/models/offer_model.dart';

class LikeResult {
  const LikeResult({required this.liked, required this.likesCount});

  final bool liked;
  final int likesCount;
}

class OffersService {
  OffersService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<JobTypeModel>> getJobTypes() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('job-types');

      final items = _extractList(response.data)
          .map(JobTypeModel.fromJson)
          .where((item) => item.active && item.key.isNotEmpty)
          .toList();

      items.sort((a, b) => a.name.compareTo(b.name));
      return List.unmodifiable(items);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<List<OfferModel>> getOffers({
    String? jobTypeKey,
    String? contractType,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'offers',
        queryParameters: {
          if (jobTypeKey != null && jobTypeKey.isNotEmpty)
            'jobTypeKey': jobTypeKey,
          if (contractType != null && contractType.isNotEmpty)
            'contractType': contractType,
        },
      );

      return _extractList(response.data)
          .map(OfferModel.fromJson)
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<OfferModel> getOffer(String offerId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('offers/$offerId');
      final data = _extractObject(response.data);
      return OfferModel.fromJson(data);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<LikeResult> setLike({
    required String offerId,
    required bool shouldLike,
  }) async {
    try {
      final response = shouldLike
          ? await _dio.post<Map<String, dynamic>>('offers/$offerId/like')
          : await _dio.delete<Map<String, dynamic>>('offers/$offerId/like');

      final data = _extractObject(response.data);

      return LikeResult(
        liked: data['liked'] == true,
        likesCount: _toInt(data['likesCount']),
      );
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> applyToOffer({
    required String offerId,
    required String comment,
    required List<Map<String, dynamic>> answers,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'offers/$offerId/apply',
        data: {'comment': comment, 'answers': answers},
      );

      final responseData = response.data;
      if (responseData?['ok'] == false) {
        throw ApiException(
          responseData?['error']?.toString() ??
              'No fue posible enviar la aplicación.',
        );
      }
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
        responseData['error']?.toString() ?? 'No fue posible cargar los datos.',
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
        responseData['error']?.toString() ??
            'La operación no pudo completarse.',
      );
    }

    final data = responseData['data'];
    if (data is! Map) {
      throw const ApiException('El formato recibido no es válido.');
    }

    return Map<String, dynamic>.from(data);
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

    if (error.response?.statusCode == 401) {
      return const ApiException(
        'Tu sesión venció. Cierra sesión e inicia nuevamente.',
        statusCode: 401,
      );
    }

    if (error.response?.statusCode == 409) {
      return const ApiException(
        'Ya realizaste esta acción anteriormente.',
        statusCode: 409,
      );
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

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
