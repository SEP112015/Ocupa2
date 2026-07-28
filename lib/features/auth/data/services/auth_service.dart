import 'package:dio/dio.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/core/network/api_client.dart';
import 'package:ocupa2_app/features/auth/data/models/auth_session.dart';
import 'package:ocupa2_app/features/auth/data/models/user_model.dart';

class AuthService {
  AuthService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<AuthSession> register({
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String referralMatricula,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'auth/register',
        data: {
          'email': email.trim(),
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'password': password,
          'referralMatricula': referralMatricula.trim(),
        },
      );

      return AuthSession.fromJson(_extractData(response.data));
    } on DioException catch (error) {
      throw _toApiException(error);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'auth/login',
        data: {'email': email.trim(), 'password': password},
      );

      return AuthSession.fromJson(_extractData(response.data));
    } on DioException catch (error) {
      throw _toApiException(error);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<void> forgotPassword({
    required String email,
    required String referralMatricula,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        'auth/forgot-password',
        data: {
          'email': email.trim(),
          'referralMatricula': referralMatricula.trim(),
        },
      );
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('me');
      final data = _extractData(response.data);
      final possibleUser = data['user'];

      if (possibleUser is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(possibleUser));
      }

      return UserModel.fromJson(data);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<UserModel> updateProfile({
    required String firstName,
    required String lastName,
    required String cedula,
    required String gender,
    required String birthDate,
  }) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        'me/profile',
        data: {
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'cedula': cedula.trim(),
          'gender': gender,
          'birthDate': birthDate,
        },
      );

      final data = _extractData(response.data);
      final possibleUser = data['user'];

      if (possibleUser is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(possibleUser));
      }

      return UserModel.fromJson(data);
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> changePassword({required String password}) async {
    try {
      await _dio.put<Map<String, dynamic>>(
        'me/password',
        data: {'password': password},
      );
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Map<String, dynamic> _extractData(Map<String, dynamic>? responseData) {
    if (responseData == null) {
      throw const ApiException('El servidor respondió sin datos.');
    }

    if (responseData['ok'] == false) {
      final message = responseData['error']?.toString();
      throw ApiException(
        message?.isNotEmpty == true ? message! : 'La operación no fue exitosa.',
      );
    }

    final data = responseData['data'];

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    return responseData;
  }

  ApiException _toApiException(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    if (responseData is Map) {
      final map = Map<String, dynamic>.from(responseData);
      final serverMessage =
          map['error']?.toString() ?? map['message']?.toString();

      if (serverMessage != null && serverMessage.isNotEmpty) {
        return ApiException(serverMessage, statusCode: statusCode);
      }
    }

    switch (statusCode) {
      case 401:
        return const ApiException('Correo o contraseña incorrectos.');
      case 409:
        return const ApiException('Este correo ya está registrado.');
      case 422:
        return const ApiException(
          'Revisa la matrícula y los datos introducidos.',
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
      statusCode: statusCode,
    );
  }
}
