import 'package:ocupa2_app/features/auth/data/models/user_model.dart';

class AuthSession {
  const AuthSession({
    required this.token,
    required this.tokenType,
    required this.user,
  });

  final String token;
  final String tokenType;
  final UserModel user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];

    if (userJson is! Map) {
      throw const FormatException(
        'La respuesta de autenticación no contiene el usuario.',
      );
    }

    return AuthSession(
      token: json['token']?.toString() ?? '',
      tokenType: json['tokenType']?.toString() ?? 'Bearer',
      user: UserModel.fromJson(Map<String, dynamic>.from(userJson)),
    );
  }

  AuthSession copyWith({String? token, String? tokenType, UserModel? user}) {
    return AuthSession(
      token: token ?? this.token,
      tokenType: tokenType ?? this.tokenType,
      user: user ?? this.user,
    );
  }
}
