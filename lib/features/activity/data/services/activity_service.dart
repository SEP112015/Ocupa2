import 'package:dio/dio.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/core/network/api_client.dart';
import 'package:ocupa2_app/features/activity/data/models/candidate_application_model.dart';
import 'package:ocupa2_app/features/activity/data/models/contract_model.dart';
import 'package:ocupa2_app/features/activity/data/models/my_application_model.dart';
import 'package:ocupa2_app/features/offers/data/models/offer_model.dart';

class ActivityService {
  ActivityService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<OfferModel>> getMyOffers() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('me/offers');
      return _extractList(response.data)
          .map(OfferModel.fromJson)
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<List<MyApplicationModel>> getMyApplications() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('me/applications');
      return _extractList(response.data)
          .map(MyApplicationModel.fromJson)
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<List<ContractModel>> getMyContracts() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('me/contracts');
      return _extractList(response.data)
          .map(ContractModel.fromJson)
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<ContractModel> getContract(String contractId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'contracts/$contractId',
      );
      return ContractModel.fromJson(_extractObject(response.data));
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<List<CandidateApplicationModel>> getOfferApplications(
    String offerId,
  ) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'offers/$offerId/applications',
      );

      return _extractList(response.data)
          .map(CandidateApplicationModel.fromJson)
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> updateApplication({
    required String applicationId,
    int? rating,
    String? status,
    double? salary,
    String currency = 'DOP',
    DateTime? startDate,
    String? duration,
  }) async {
    final data = <String, dynamic>{};

    if (rating != null) {
      data['rating'] = rating;
    }
    if (status != null && status.isNotEmpty) {
      data['status'] = status;
    }

    if (status == 'winner' &&
        salary != null &&
        salary > 0 &&
        startDate != null &&
        duration != null &&
        duration.trim().isNotEmpty) {
      data.addAll({
        'salary': salary,
        'currency': currency,
        'startDate': _dateOnly(startDate),
        'duration': duration.trim(),
      });
    }

    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        'applications/$applicationId',
        data: data,
      );
      _ensureOk(response.data, 'No fue posible actualizar el candidato.');
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> deactivateOffer(String offerId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'offers/$offerId/deactivate',
      );
      _ensureOk(response.data, 'No fue posible desactivar la oferta.');
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> updateContractTerms({
    required String contractId,
    required double salary,
    required DateTime startDate,
    required String duration,
    String currency = 'DOP',
  }) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        'contracts/$contractId/terms',
        data: {
          'salary': salary,
          'currency': currency,
          'startDate': _dateOnly(startDate),
          'duration': duration.trim(),
        },
      );
      _ensureOk(response.data, 'No fue posible actualizar los términos.');
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> acceptContract(String contractId) async {
    await _postContractAction(
      contractId: contractId,
      action: 'accept',
      fallbackMessage: 'No fue posible aceptar el contrato.',
    );
  }

  Future<void> rejectContract(String contractId) async {
    await _postContractAction(
      contractId: contractId,
      action: 'reject',
      fallbackMessage: 'No fue posible rechazar el contrato.',
    );
  }

  Future<void> addContractComment({
    required String contractId,
    required String body,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'contracts/$contractId/comments',
        data: {'body': body.trim()},
      );
      _ensureOk(response.data, 'No fue posible agregar el comentario.');
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> addContractPhoto({
    required String contractId,
    required String imagePath,
    required String description,
  }) async {
    try {
      final filename = imagePath.split(RegExp(r'[\\/]')).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(imagePath, filename: filename),
      });

      final uploadResponse = await _dio.post<Map<String, dynamic>>(
        'uploads',
        data: formData,
      );
      final uploadData = _extractObject(uploadResponse.data);
      final url = uploadData['url']?.toString().trim() ?? '';

      if (url.isEmpty) {
        throw const ApiException('La API no devolvió la URL de la imagen.');
      }

      final response = await _dio.post<Map<String, dynamic>>(
        'contracts/$contractId/photos',
        data: {'photo': url, 'description': description.trim()},
      );
      _ensureOk(response.data, 'No fue posible agregar la foto.');
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> cancelContract({
    required String contractId,
    required String justification,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'contracts/$contractId/cancel',
        data: {'justification': justification.trim()},
      );
      _ensureOk(response.data, 'No fue posible cancelar el contrato.');
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> _postContractAction({
    required String contractId,
    required String action,
    required String fallbackMessage,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'contracts/$contractId/$action',
      );
      _ensureOk(response.data, fallbackMessage);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  void _ensureOk(Map<String, dynamic>? responseData, String fallbackMessage) {
    if (responseData?['ok'] == false) {
      throw ApiException(responseData?['error']?.toString() ?? fallbackMessage);
    }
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

  ApiException _toApiException(DioException error) {
    final responseData = error.response?.data;

    if (responseData is Map) {
      final map = Map<String, dynamic>.from(responseData);
      final message = map['error']?.toString() ?? map['message']?.toString();

      if (message != null && message.isNotEmpty) {
        return ApiException(message, statusCode: error.response?.statusCode);
      }
    }

    return ApiException(
      error.response?.statusCode == 401
          ? 'Tu sesión venció. Inicia sesión nuevamente.'
          : error.message ?? 'Ocurrió un error inesperado.',
      statusCode: error.response?.statusCode,
    );
  }

  static String _dateOnly(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
