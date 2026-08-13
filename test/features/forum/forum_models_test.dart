import 'package:flutter_test/flutter_test.dart';
import 'package:ocupa2_app/features/forum/data/models/forum_topic_detail_model.dart';
import 'package:ocupa2_app/features/forum/data/models/forum_topic_model.dart';

void main() {
  test('ForumTopicModel interpreta la estructura documentada por la API', () {
    final model = ForumTopicModel.fromJson({
      'id': 'topic-1',
      'title': '¿Dónde consiguieron su primer empleo?',
      'description': 'Cuenten su experiencia.',
      'author': {'id': 'user-1', 'nombre': 'Sebastian'},
      'commentsCount': 3,
      'createdAt': '2026-08-13T12:00:00+00:00',
      'lastActivityAt': '2026-08-13T13:00:00+00:00',
    });

    expect(model.id, 'topic-1');
    expect(model.author.nombre, 'Sebastian');
    expect(model.commentsCount, 3);
    expect(model.lastActivityAt, isNotNull);
  });

  test('ForumTopicDetailModel interpreta comentarios anidados', () {
    final model = ForumTopicDetailModel.fromJson({
      'id': 'topic-1',
      'title': 'Primer empleo',
      'description': 'Comparte tu experiencia.',
      'author': {'id': 'user-1', 'nombre': 'Sebastian'},
      'commentsCount': 1,
      'comments': [
        {
          'id': 'comment-1',
          'body': 'En una empresa de software.',
          'author': {'id': 'user-2', 'nombre': 'Ana'},
          'createdAt': '2026-08-13T13:30:00+00:00',
        },
      ],
    });

    expect(model.comments, hasLength(1));
    expect(model.comments.first.body, 'En una empresa de software.');
    expect(model.comments.first.author.nombre, 'Ana');
  });
}
