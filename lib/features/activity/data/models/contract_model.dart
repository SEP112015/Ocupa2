class ContractPartyModel {
  const ContractPartyModel({
    required this.id,
    required this.nombre,
    required this.email,
  });

  final String id;
  final String nombre;
  final String email;

  factory ContractPartyModel.fromJson(Map<String, dynamic> json) {
    return ContractPartyModel(
      id: json['id']?.toString() ?? '',
      nombre: json['nombre']?.toString().trim() ?? '',
      email: json['email']?.toString().trim() ?? '',
    );
  }
}

class ContractModel {
  const ContractModel({
    required this.id,
    required this.offerId,
    required this.jobTypeName,
    required this.myRole,
    required this.currency,
    required this.duration,
    required this.status,
    this.contratante,
    this.contratado,
    this.salary,
    this.startDate,
    this.createdAt,
    this.acceptedAt,
    this.cancelJustification,
    this.cancelledAt,
  });

  final String id;
  final String offerId;
  final String jobTypeName;
  final ContractPartyModel? contratante;
  final ContractPartyModel? contratado;
  final String myRole;
  final double? salary;
  final String currency;
  final DateTime? startDate;
  final String duration;
  final String status;
  final DateTime? createdAt;
  final DateTime? acceptedAt;
  final String? cancelJustification;
  final DateTime? cancelledAt;

  factory ContractModel.fromJson(Map<String, dynamic> json) {
    final rawContratante = json['contratante'];
    final rawContratado = json['contratado'];

    return ContractModel(
      id: json['id']?.toString() ?? '',
      offerId: json['offerId']?.toString() ?? '',
      jobTypeName: json['jobTypeName']?.toString().trim() ?? 'Contrato',
      contratante: rawContratante is Map
          ? ContractPartyModel.fromJson(
              Map<String, dynamic>.from(rawContratante),
            )
          : null,
      contratado: rawContratado is Map
          ? ContractPartyModel.fromJson(
              Map<String, dynamic>.from(rawContratado),
            )
          : null,
      myRole: json['myRole']?.toString().trim() ?? '',
      salary: _nullableDouble(json['salary']),
      currency: json['currency']?.toString().trim() ?? 'DOP',
      startDate: DateTime.tryParse(json['startDate']?.toString() ?? ''),
      duration: json['duration']?.toString().trim() ?? '',
      status: json['status']?.toString().trim() ?? 'pending',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      acceptedAt: DateTime.tryParse(json['acceptedAt']?.toString() ?? ''),
      cancelJustification: _nullableString(json['cancelJustification']),
      cancelledAt: DateTime.tryParse(json['cancelledAt']?.toString() ?? ''),
    );
  }

  static double? _nullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static String? _nullableString(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
