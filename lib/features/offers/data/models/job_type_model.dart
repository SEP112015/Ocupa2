import 'package:ocupa2_app/features/offers/data/models/custom_field_model.dart';

class JobTypeModel {
  const JobTypeModel({
    required this.id,
    required this.key,
    required this.name,
    required this.active,
    required this.customFields,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String key;
  final String name;
  final bool active;
  final List<CustomFieldModel> customFields;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory JobTypeModel.fromJson(Map<String, dynamic> json) {
    final fields = json['customFields'];

    return JobTypeModel(
      id: json['id']?.toString() ?? '',
      key: json['key']?.toString().trim() ?? '',
      name: json['name']?.toString().trim() ?? '',
      active: json['active'] != false,
      customFields: fields is List
          ? fields
                .whereType<Map>()
                .map(
                  (item) => CustomFieldModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const [],
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    );
  }
}
