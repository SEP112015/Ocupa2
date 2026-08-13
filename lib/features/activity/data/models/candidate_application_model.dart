class CandidateProfileModel {
  const CandidateProfileModel({
    required this.id,
    required this.nombre,
    required this.firstName,
    required this.lastName,
    this.gender,
  });

  final String id;
  final String nombre;
  final String firstName;
  final String lastName;
  final String? gender;

  String get displayName {
    final full = '$firstName $lastName'.trim();
    if (full.isNotEmpty) return full;
    if (nombre.trim().isNotEmpty) return nombre.trim();
    return 'Candidato';
  }

  factory CandidateProfileModel.fromJson(Map<String, dynamic> json) {
    return CandidateProfileModel(
      id: json['id']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      gender: _nullableString(json['gender']),
    );
  }

  static String? _nullableString(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}

class CandidateExperienceModel {
  const CandidateExperienceModel({
    required this.id,
    required this.title,
    required this.description,
    this.jobTypeKey,
    this.certificateImage,
  });

  final String id;
  final String title;
  final String description;
  final String? jobTypeKey;
  final String? certificateImage;

  factory CandidateExperienceModel.fromJson(Map<String, dynamic> json) {
    return CandidateExperienceModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      jobTypeKey: _nullableString(json['jobTypeKey']),
      certificateImage: _nullableString(json['certificateImage']),
    );
  }

  static String? _nullableString(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}

class CandidateApplicationModel {
  const CandidateApplicationModel({
    required this.id,
    required this.offerId,
    required this.applicantId,
    required this.comment,
    required this.answers,
    required this.status,
    required this.applicant,
    required this.experiences,
    this.rating,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String offerId;
  final String applicantId;
  final String comment;
  final List<Map<String, dynamic>> answers;
  final int? rating;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final CandidateProfileModel applicant;
  final List<CandidateExperienceModel> experiences;

  factory CandidateApplicationModel.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'];
    final rawApplicant = json['applicant'];
    final rawExperiences = json['experiences'];

    return CandidateApplicationModel(
      id: json['id']?.toString() ?? '',
      offerId: json['offerId']?.toString() ?? '',
      applicantId: json['applicantId']?.toString() ?? '',
      comment: json['comment']?.toString().trim() ?? '',
      answers: rawAnswers is List
          ? rawAnswers
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList(growable: false)
          : const [],
      rating: _nullableInt(json['rating']),
      status: json['status']?.toString().trim() ?? 'applied',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
      applicant: rawApplicant is Map
          ? CandidateProfileModel.fromJson(
              Map<String, dynamic>.from(rawApplicant),
            )
          : const CandidateProfileModel(
              id: '',
              nombre: '',
              firstName: '',
              lastName: '',
            ),
      experiences: rawExperiences is List
          ? rawExperiences
                .whereType<Map>()
                .map(
                  (item) => CandidateExperienceModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const [],
    );
  }

  static int? _nullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
