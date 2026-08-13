import 'package:ocupa2_app/features/offers/data/models/offer_model.dart';

class MyApplicationModel {
  const MyApplicationModel({
    required this.id,
    required this.offerId,
    required this.applicantId,
    required this.comment,
    required this.answers,
    required this.status,
    required this.offer,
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
  final OfferModel offer;

  factory MyApplicationModel.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'];
    final rawOffer = json['offer'];

    return MyApplicationModel(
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
      offer: rawOffer is Map
          ? OfferModel.fromJson(Map<String, dynamic>.from(rawOffer))
          : OfferModel.fromJson(const <String, dynamic>{}),
    );
  }

  static int? _nullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
