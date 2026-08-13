import 'package:flutter_test/flutter_test.dart';
import 'package:ocupa2_app/features/activity/data/models/contract_model.dart';

void main() {
  test('parsea el detalle real de un contrato pendiente', () {
    final model = ContractModel.fromJson({
      'id': '6a7766a4c45bc7f57404dd9b',
      'offerId': '6a77664711e62cf17b0fb020',
      'jobTypeName': 'Cuidado de mayores',
      'contratante': {
        'id': 'owner-1',
        'nombre': 'Sebastian Escaño',
        'email': 'owner@example.com',
      },
      'contratado': {
        'id': 'worker-1',
        'nombre': 'Sebastian Test 1',
        'email': 'worker@example.com',
      },
      'myRole': 'contratante',
      'salary': 100000,
      'currency': 'DOP',
      'startDate': '2026-08-24T00:00:00+00:00',
      'duration': '3 días',
      'status': 'pending',
      'commentsCount': 0,
      'photosCount': 0,
      'comments': [],
      'photos': [],
    });

    expect(model.jobTypeName, 'Cuidado de mayores');
    expect(model.isContratante, isTrue);
    expect(model.isPending, isTrue);
    expect(model.hasTerms, isTrue);
    expect(model.salary, 100000);
    expect(model.otherParty?.nombre, 'Sebastian Test 1');
  });

  test('parsea comentarios y fotos de un contrato activo', () {
    final model = ContractModel.fromJson({
      'id': 'contract-1',
      'offerId': 'offer-1',
      'jobTypeName': 'Electricista',
      'myRole': 'contratado',
      'salary': 25000,
      'currency': 'DOP',
      'startDate': '2026-08-15T00:00:00+00:00',
      'duration': '1 mes',
      'status': 'active',
      'comments': [
        {
          'by': {
            'id': 'user-1',
            'nombre': 'Persona Uno',
            'email': 'uno@example.com',
          },
          'body': 'Trabajo iniciado.',
          'createdAt': '2026-08-15T12:00:00+00:00',
        },
      ],
      'photos': [
        {
          'by': {
            'id': 'user-2',
            'nombre': 'Persona Dos',
            'email': 'dos@example.com',
          },
          'url': 'https://example.com/photo.jpg',
          'description': 'Avance del trabajo',
          'createdAt': '2026-08-15T13:00:00+00:00',
        },
      ],
    });

    expect(model.isActive, isTrue);
    expect(model.comments, hasLength(1));
    expect(model.comments.first.body, 'Trabajo iniciado.');
    expect(model.photos, hasLength(1));
    expect(model.photos.first.description, 'Avance del trabajo');
    expect(model.commentsCount, 1);
    expect(model.photosCount, 1);
  });
}
