import 'package:ocupa2_app/features/offers/data/models/offer_question_model.dart';

class OfferLocation {
  const OfferLocation({required this.lat, required this.lng});

  final double lat;
  final double lng;

  bool get hasCoordinates => lat != 0 || lng != 0;

  factory OfferLocation.fromJson(Map<String, dynamic> json) {
    return OfferLocation(
      lat: _toDouble(json['lat']),
      lng: _toDouble(json['lng']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class OfferPayment {
  const OfferPayment({
    required this.amount,
    required this.currency,
    required this.period,
  });

  final double amount;
  final String currency;
  final String period;

  factory OfferPayment.fromJson(Map<String, dynamic> json) {
    return OfferPayment(
      amount: _toDouble(json['amount']),
      currency: json['currency']?.toString().trim() ?? 'DOP',
      period: json['period']?.toString().trim() ?? '',
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class OfferModel {
  const OfferModel({
    required this.id,
    required this.jobTypeKey,
    required this.jobTypeName,
    required this.contractType,
    required this.description,
    required this.address,
    required this.location,
    required this.payment,
    required this.photo,
    required this.customAnswers,
    required this.questions,
    required this.status,
    required this.applicantsCount,
    required this.likesCount,
    required this.isIdentityRevealed,
    required this.likedByMe,
    this.deadline,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String jobTypeKey;
  final String jobTypeName;
  final String contractType;
  final String description;
  final String address;
  final OfferLocation location;
  final OfferPayment payment;
  final String photo;
  final DateTime? deadline;
  final Map<String, dynamic> customAnswers;
  final List<OfferQuestionModel> questions;
  final String status;
  final int applicantsCount;
  final int likesCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isIdentityRevealed;
  final bool likedByMe;

  bool get isPublished => status == 'published';

  OfferModel copyWith({
    int? applicantsCount,
    int? likesCount,
    bool? likedByMe,
    bool? isIdentityRevealed,
  }) {
    return OfferModel(
      id: id,
      jobTypeKey: jobTypeKey,
      jobTypeName: jobTypeName,
      contractType: contractType,
      description: description,
      address: address,
      location: location,
      payment: payment,
      photo: photo,
      deadline: deadline,
      customAnswers: customAnswers,
      questions: questions,
      status: status,
      applicantsCount: applicantsCount ?? this.applicantsCount,
      likesCount: likesCount ?? this.likesCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isIdentityRevealed: isIdentityRevealed ?? this.isIdentityRevealed,
      likedByMe: likedByMe ?? this.likedByMe,
    );
  }

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    final rawLocation = json['location'];
    final rawPayment = json['payment'];
    final rawQuestions = json['questions'];
    final rawCustomAnswers = json['customAnswers'];

    return OfferModel(
      id: json['id']?.toString() ?? '',
      jobTypeKey: json['jobTypeKey']?.toString().trim() ?? '',
      jobTypeName: json['jobTypeName']?.toString().trim() ?? 'Oferta',
      contractType: json['contractType']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      address: json['address']?.toString().trim() ?? '',
      location: rawLocation is Map
          ? OfferLocation.fromJson(Map<String, dynamic>.from(rawLocation))
          : const OfferLocation(lat: 0, lng: 0),
      payment: rawPayment is Map
          ? OfferPayment.fromJson(Map<String, dynamic>.from(rawPayment))
          : const OfferPayment(amount: 0, currency: 'DOP', period: ''),
      photo: json['photo']?.toString().trim() ?? '',
      deadline: DateTime.tryParse(json['deadline']?.toString() ?? ''),
      customAnswers: rawCustomAnswers is Map
          ? Map<String, dynamic>.from(rawCustomAnswers)
          : const {},
      questions: rawQuestions is List
          ? rawQuestions
                .whereType<Map>()
                .map(
                  (item) => OfferQuestionModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const [],
      status: json['status']?.toString().trim() ?? '',
      applicantsCount: _toInt(json['applicantsCount']),
      likesCount: _toInt(json['likesCount']),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
      isIdentityRevealed: json['isIdentityRevealed'] == true,
      likedByMe: json['likedByMe'] == true,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
