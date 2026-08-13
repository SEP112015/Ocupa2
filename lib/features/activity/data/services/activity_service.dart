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
    final data = <String, dynamic>{
      'rating': ?rating,
      if (status != null && status.isNotEmpty) 'status': status,
    };

    final hasCompleteTerms =
        salary != null &&
        salary > 0 &&
        startDate != null &&
        duration != null &&
        duration.trim().isNotEmpty;

    if (status == 'winner' && hasCompleteTerms) {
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

      if (response.data?['ok'] == false) {
        throw ApiException(
          response.data?['error']?.toString() ??
              'No fue posible actualizar el candidato.',
        );
      }
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> deactivateOffer(String offerId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'offers/$offerId/deactivate',
      );

      if (response.data?['ok'] == false) {
        throw ApiException(
          response.data?['error']?.toString() ??
              'No fue posible desactivar la oferta.',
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
