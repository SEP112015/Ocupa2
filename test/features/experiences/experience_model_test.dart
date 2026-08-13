import 'package:flutter_test/flutter_test.dart';
import 'package:ocupa2_app/features/experiences/data/models/experience_model.dart';

void main() {
  test('ExperienceModel interpreta los campos esperados de la API', () {
    final model = ExperienceModel.fromJson({
      'id': 'exp-1',
      'title': 'Electricista auxiliar',
      'description': 'Instalación y mantenimiento básico.',
      'jobTypeKey': 'electricista',
      'certificateImage': 'https://example.com/certificado.jpg',
      'createdAt': '2026-08-13T10:00:00+00:00',
    });

    expect(model.id, 'exp-1');
    expect(model.title, 'Electricista auxiliar');
    expect(model.jobTypeKey, 'electricista');
    expect(model.hasCertificate, isTrue);
    expect(model.createdAt, isNotNull);
  });

  test('ExperienceModel tolera campos opcionales ausentes', () {
    final model = ExperienceModel.fromJson({
      '_id': 'exp-2',
      'title': 'Proyecto universitario',
      'description': 'Desarrollo de una aplicación móvil.',
    });

    expect(model.id, 'exp-2');
    expect(model.jobTypeKey, isNull);
    expect(model.certificateImage, isNull);
    expect(model.hasCertificate, isFalse);
  });
}
