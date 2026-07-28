class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.profileCompleted,
    this.nombre,
    this.cedula,
    this.gender,
    this.birthDate,
    this.referralMatricula,
    this.role,
    this.createdAt,
    this.lastLoginAt,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? nombre;
  final String? cedula;
  final String? gender;
  final String? birthDate;
  final bool profileCompleted;
  final String? referralMatricula;
  final String? role;
  final String? createdAt;
  final String? lastLoginAt;

  String get fullName {
    final value = '$firstName $lastName'.trim();
    return value.isEmpty ? (nombre ?? email) : value;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: _stringValue(json['id']),
      email: _stringValue(json['email']),
      firstName: _stringValue(json['firstName']),
      lastName: _stringValue(json['lastName']),
      nombre: _nullableString(json['nombre']),
      cedula: _nullableString(json['cedula']),
      gender: _nullableString(json['gender']),
      birthDate: _nullableString(json['birthDate']),
      profileCompleted: json['profileCompleted'] == true,
      referralMatricula: _nullableString(json['referralMatricula']),
      role: _nullableString(json['role']),
      createdAt: _nullableString(json['createdAt']),
      lastLoginAt: _nullableString(json['lastLoginAt']),
    );
  }

  static String _stringValue(dynamic value) {
    return value?.toString() ?? '';
  }

  static String? _nullableString(dynamic value) {
    final text = value?.toString();
    return text == null || text.isEmpty ? null : text;
  }
}
