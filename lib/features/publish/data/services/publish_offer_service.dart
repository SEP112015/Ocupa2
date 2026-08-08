import 'package:dio/dio.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/core/network/api_client.dart';
import 'package:ocupa2_app/features/publish/data/models/payment_record.dart';

class PublishOfferService {
  PublishOfferService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<String> uploadImage(String path) async {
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
        throw const ApiException('La API no devolvió la URL de la imagen.');
      }

      return url;
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<String> createPublicationPayment({
    required String cardNumber,
    required String cvv,
    required int expMonth,
    required int expYear,
    String? cardholder,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'payments',
        data: {
          'cardNumber': cardNumber.replaceAll(RegExp(r'\s+'), ''),
          'cvv': cvv.trim(),
          'expMonth': expMonth,
          'expYear': expYear,
          if (cardholder != null && cardholder.trim().isNotEmpty)
            'cardholder': cardholder.trim(),
        },
      );

      final data = _extractObject(response.data);
      final id =
          data['id']?.toString() ??
          data['paymentId']?.toString() ??
          data['_id']?.toString() ??
          '';

      if (id.isEmpty) {
        throw const ApiException(
          'El pago fue procesado, pero la API no devolvió su identificador.',
        );
      }

      return id;
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<String?> createOffer({
    required String jobTypeKey,
    required String contractType,
    required String description,
    required String address,
    required String photoUrl,
    required String paymentId,
    required double lat,
    required double lng,
    required double workPaymentAmount,
    required String workPaymentPeriod,
    required DateTime deadline,
    required Map<String, dynamic> customAnswers,
    required List<Map<String, dynamic>> questions,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'offers',
        data: {
          'jobTypeKey': jobTypeKey,
          'contractType': contractType,
          'description': description.trim(),
          'address': address.trim(),
          'photo': photoUrl,
          'paymentId': paymentId,
          'location': {'lat': lat, 'lng': lng},
          'payment': {
            'amount': workPaymentAmount,
            'currency': 'DOP',
            'period': workPaymentPeriod,
          },
          'deadline': _formatDate(deadline),
          'customAnswers': customAnswers,
          'questions': questions,
        },
      );

      if (response.data?['ok'] == false) {
        throw ApiException(
          response.data?['error']?.toString() ??
              'No fue posible publicar la oferta.',
        );
      }

      final rawData = response.data?['data'];
      if (rawData is Map) {
        final data = Map<String, dynamic>.from(rawData);
        return data['id']?.toString() ?? data['_id']?.toString();
      }

      return null;
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<List<PaymentRecord>> getMyPayments() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('me/payments');
      final items = _extractList(response.data);
      return items.map(PaymentRecord.fromJson).toList(growable: false);
    } on DioException catch (error) {
      throw _toApiException(error);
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
        responseData['error']?.toString() ?? 'No fue posible cargar los pagos.',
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
      final data = Map<String, dynamic>.from(responseData);
      final message = data['error']?.toString() ?? data['message']?.toString();
      if (message != null && message.isNotEmpty) {
        return ApiException(message, statusCode: error.response?.statusCode);
      }
    }

    return switch (error.response?.statusCode) {
      401 => const ApiException('Tu sesión venció.', statusCode: 401),
      402 => const ApiException(
        'El pago fue rechazado. Revisa los datos de la tarjeta.',
        statusCode: 402,
      ),
      422 => const ApiException(
        'Hay datos inválidos o incompletos en el formulario.',
        statusCode: 422,
      ),
      _ => ApiException(
        error.message ?? 'Ocurrió un error inesperado.',
        statusCode: error.response?.statusCode,
      ),
    };
  }

  static String _formatDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}
