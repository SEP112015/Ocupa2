import 'package:dio/dio.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/core/network/api_client.dart';
import 'package:ocupa2_app/features/experiences/data/models/experience_model.dart';

class ExperiencesService {
  ExperiencesService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<ExperienceModel>> getMyExperiences() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('me/experiences');
      final items = _extractList(response.data);

      return items
          .map(ExperienceModel.fromJson)
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> createExperience({
    required String title,
    required String description,
    String? jobTypeKey,
    String? certificateImage,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'me/experiences',
        data: {
          'title': title.trim(),
          'description': description.trim(),
          if (jobTypeKey != null && jobTypeKey.trim().isNotEmpty)
            'jobTypeKey': jobTypeKey.trim(),
          if (certificateImage != null && certificateImage.trim().isNotEmpty)
            'certificateImage': certificateImage.trim(),
        },
      );

      if (response.data?['ok'] == false) {
        throw ApiException(
          response.data?['error']?.toString() ??
              'No fue posible guardar la experiencia.',
        );
      }
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> deleteExperience(String experienceId) async {
    try {
      final response = await _dio.delete<Map<String, dynamic>>(
        'me/experiences/$experienceId',
      );

      if (response.data?['ok'] == false) {
        throw ApiException(
          response.data?['error']?.toString() ??
              'No fue posible eliminar la experiencia.',
        );
      }
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<String> uploadCertificate(String path) async {
    try {
      final filename = path.split(RegExp(r'[\\/]')).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(path, filename: filename),
      });

      final response = await _dio.post<Map<String, dynamic>>(
        'uploads',
        data: formData,
      );

      final data = _extractObject(response.data);
      final url = data['url']?.toString().trim() ?? '';

      if (url.isEmpty) {
        throw const ApiException(
          'La API no devolvió la URL del certificado.',
        );
      }

      return url;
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
        responseData['error']?.toString() ??
            'No fue posible cargar las experiencias.',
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

    return switch (error.response?.statusCode) {
      401 => const ApiException(
        'Tu sesión venció. Cierra sesión e inicia nuevamente.',
        statusCode: 401,
      ),
      404 => const ApiException(
        'La experiencia ya no existe.',
        statusCode: 404,
      ),
      422 => const ApiException(
        'Revisa los datos de la experiencia o el formato del certificado.',
        statusCode: 422,
      ),
      502 => const ApiException(
        'No fue posible almacenar la imagen del certificado.',
        statusCode: 502,
      ),
      _ => ApiException(
        error.message ?? 'Ocurrió un error inesperado.',
        statusCode: error.response?.statusCode,
      ),
    };
  }
}
