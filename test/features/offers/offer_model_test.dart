import 'package:flutter_test/flutter_test.dart';
import 'package:ocupa2_app/features/offers/data/models/offer_model.dart';

void main() {
  test('parsea una oferta con respuestas personalizadas', () {
    final offer = OfferModel.fromJson({
      'id': 'offer-1',
      'jobTypeKey': 'chofer',
      'jobTypeName': 'Chofer',
      'contractType': 'temporal',
      'description': 'Entregas en Santo Domingo',
      'address': 'Santo Domingo',
      'location': {'lat': 18.4861, 'lng': -69.9312},
      'payment': {'amount': 35000, 'currency': 'DOP', 'period': 'total'},
      'photo': 'https://example.com/image.png',
      'customAnswers': {'categoria_licencia': '03'},
      'questions': [
        {
          'id': 'q1',
          'label': '¿Posee licencia vigente?',
          'type': 'text',
          'required': true,
        },
      ],
      'status': 'published',
      'applicantsCount': 1,
      'likesCount': 2,
      'likedByMe': false,
      'isIdentityRevealed': false,
    });

    expect(offer.id, 'offer-1');
    expect(offer.payment.amount, 35000);
    expect(offer.customAnswers['categoria_licencia'], '03');
    expect(offer.questions.single.id, 'q1');
  });

  test('acepta customAnswers como lista vacía', () {
    final offer = OfferModel.fromJson({
      'id': 'offer-2',
      'customAnswers': [],
      'questions': [],
    });

    expect(offer.customAnswers, isEmpty);
    expect(offer.questions, isEmpty);
  });
}
