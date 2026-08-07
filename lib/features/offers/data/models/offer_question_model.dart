class OfferQuestionModel {
  const OfferQuestionModel({
    required this.id,
    required this.label,
    required this.type,
    required this.required,
    required this.options,
  });

  final String id;
  final String label;
  final String type;
  final bool required;
  final List<String> options;

  factory OfferQuestionModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];

    return OfferQuestionModel(
      id: json['id']?.toString().trim() ?? '',
      label: json['label']?.toString().trim() ?? '',
      type: json['type']?.toString().trim() ?? 'text',
      required: json['required'] == true,
      options: rawOptions is List
          ? rawOptions
                .map((item) => item.toString())
                .where((item) => item.isNotEmpty)
                .toList(growable: false)
          : const [],
    );
  }
}
