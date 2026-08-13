class ExperienceModel {
  const ExperienceModel({
    required this.id,
    required this.title,
    required this.description,
    this.jobTypeKey,
    this.jobTypeName,
    this.certificateImage,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String? jobTypeKey;
  final String? jobTypeName;
  final String? certificateImage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasCertificate =>
      certificateImage != null && certificateImage!.trim().isNotEmpty;

  factory ExperienceModel.fromJson(Map<String, dynamic> json) {
    String? optionalString(dynamic value) {
      final text = value?.toString().trim();
      return text == null || text.isEmpty ? null : text;
    }

    return ExperienceModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      jobTypeKey: optionalString(json['jobTypeKey']),
      jobTypeName: optionalString(json['jobTypeName']),
      certificateImage: optionalString(json['certificateImage']),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    );
  }
}
