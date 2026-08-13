import 'package:flutter_test/flutter_test.dart';
import 'package:ocupa2_app/features/activity/data/models/candidate_application_model.dart';
import 'package:ocupa2_app/features/activity/data/models/my_application_model.dart';

void main() {
  test('parsea un candidato real de la API', () {
    final model = CandidateApplicationModel.fromJson({
      'id': '6a775a3711e62cf17b0fb01c',
      'offerId': '6a775704c45bc7f57404dd94',
      'applicantId': '6a775a0611e62cf17b0fb01b',
      'comment': 'Yo soy el mejor, obvio',
      'answers': [
        {'questionId': 'q1', 'value': 'Un mal día'},
      ],
      'rating': null,
      'status': 'applied',
      'applicant': {
        'id': '6a775a0611e62cf17b0fb01b',
        'nombre': 'Sebastian Test 1',
        'firstName': 'Sebastian',
        'lastName': 'Test 1',
        'gender': 'masculino',
      },
      'experiences': [],
    });

    expect(model.applicant.displayName, 'Sebastian Test 1');
    expect(model.status, 'applied');
    expect(model.answers.first['value'], 'Un mal día');
    expect(model.rating, isNull);
  });

  test('parsea mis aplicaciones con la oferta anidada', () {
    final model = MyApplicationModel.fromJson({
      'id': 'app-1',
      'offerId': 'offer-1',
      'applicantId': 'user-1',
      'comment': 'Por que soy duro',
      'answers': [],
      'rating': null,
      'status': 'applied',
      'offer': {
        'id': 'offer-1',
        'jobTypeKey': 'plomero',
        'jobTypeName': 'Plomero',
        'contractType': 'fijo',
        'description': 'un plomero para casas',
        'address': 'Santo Domingo',
        'location': {'lat': 0, 'lng': 0},
        'payment': {'amount': 30000, 'currency': 'DOP', 'period': 'mensual'},
        'photo': '',
        'customAnswers': [],
        'questions': [],
        'status': 'published',
        'applicantsCount': 1,
        'likesCount': 1,
      },
    });

    expect(model.offer.jobTypeName, 'Plomero');
    expect(model.offer.payment.amount, 30000);
    expect(model.status, 'applied');
  });
}
