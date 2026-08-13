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

class ContractCommentModel {
  const ContractCommentModel({required this.body, this.by, this.createdAt});

  final ContractPartyModel? by;
  final String body;
  final DateTime? createdAt;

  factory ContractCommentModel.fromJson(Map<String, dynamic> json) {
    final rawBy = json['by'];
    return ContractCommentModel(
      by: rawBy is Map
          ? ContractPartyModel.fromJson(Map<String, dynamic>.from(rawBy))
          : null,
      body: json['body']?.toString().trim() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }
}

class ContractPhotoModel {
  const ContractPhotoModel({
    required this.url,
    required this.description,
    this.by,
    this.createdAt,
  });

  final ContractPartyModel? by;
  final String url;
  final String description;
  final DateTime? createdAt;

  factory ContractPhotoModel.fromJson(Map<String, dynamic> json) {
    final rawBy = json['by'];
    return ContractPhotoModel(
      by: rawBy is Map
          ? ContractPartyModel.fromJson(Map<String, dynamic>.from(rawBy))
          : null,
      url: json['url']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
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
    this.cancelledBy,
    this.cancelledAt,
    this.commentsCount = 0,
    this.photosCount = 0,
    this.comments = const [],
    this.photos = const [],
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
  final ContractPartyModel? cancelledBy;
  final DateTime? cancelledAt;
  final int commentsCount;
  final int photosCount;
  final List<ContractCommentModel> comments;
  final List<ContractPhotoModel> photos;

  bool get isContratante => myRole == 'contratante';
  bool get isContratado => myRole == 'contratado';
  bool get isPending => status == 'pending';
  bool get isActive => status == 'active';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';

  ContractPartyModel? get otherParty =>
      isContratante ? contratado : contratante;

  bool get hasTerms {
    final salaryValue = salary;
    return salaryValue != null &&
        salaryValue > 0 &&
        startDate != null &&
        duration.trim().isNotEmpty;
  }

  factory ContractModel.fromJson(Map<String, dynamic> json) {
    final rawContratante = json['contratante'];
    final rawContratado = json['contratado'];
    final rawCancelledBy = json['cancelledBy'];

    final comments = _mapList(
      json['comments'],
    ).map(ContractCommentModel.fromJson).toList(growable: false);
    final photos = _mapList(
      json['photos'],
    ).map(ContractPhotoModel.fromJson).toList(growable: false);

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
      cancelledBy: rawCancelledBy is Map
          ? ContractPartyModel.fromJson(
              Map<String, dynamic>.from(rawCancelledBy),
            )
          : null,
      cancelledAt: DateTime.tryParse(json['cancelledAt']?.toString() ?? ''),
      commentsCount: _intValue(json['commentsCount'], comments.length),
      photosCount: _intValue(json['photosCount'], photos.length),
      comments: comments,
      photos: photos,
    );
  }

  static List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  static double? _nullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int _intValue(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static String? _nullableString(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
