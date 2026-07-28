class ApiConstants {
  ApiConstants._();

  // Ruta exacta para consultar el estado general de la API.
  static const String apiRoot = 'https://ocupa2.ia3x.com/apix';

  // Base para endpoints internos, por ejemplo: auth/login.
  static const String baseUrl = 'https://ocupa2.ia3x.com/apix/';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
}
