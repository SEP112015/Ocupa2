import 'package:ocupa2_app/features/forum/data/models/forum_author_model.dart';

class ForumTopicModel {
  const ForumTopicModel({
    required this.id,
    required this.title,
    required this.description,
    required this.author,
    required this.commentsCount,
    this.createdAt,
    this.lastActivityAt,
  });

  final String id;
  final String title;
  final String description;
  final ForumAuthorModel author;
  final int commentsCount;
  final DateTime? createdAt;
  final DateTime? lastActivityAt;

  factory ForumTopicModel.fromJson(Map<String, dynamic> json) {
    final rawAuthor = json['author'];

    return ForumTopicModel(
      id: json['id']?.toString().trim() ?? '',
      title: json['title']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      author: ForumAuthorModel.fromJson(
        rawAuthor is Map ? Map<String, dynamic>.from(rawAuthor) : null,
      ),
      commentsCount: _toInt(json['commentsCount']),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      lastActivityAt: DateTime.tryParse(
        json['lastActivityAt']?.toString() ?? '',
      ),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
