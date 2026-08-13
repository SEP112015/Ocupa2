import 'package:ocupa2_app/features/forum/data/models/forum_author_model.dart';

class ForumCommentModel {
  const ForumCommentModel({
    required this.id,
    required this.body,
    required this.author,
    this.createdAt,
  });

  final String id;
  final String body;
  final ForumAuthorModel author;
  final DateTime? createdAt;

  factory ForumCommentModel.fromJson(Map<String, dynamic> json) {
    final rawAuthor = json['author'];

    return ForumCommentModel(
      id: json['id']?.toString().trim() ?? '',
      body: json['body']?.toString().trim() ?? '',
      author: ForumAuthorModel.fromJson(
        rawAuthor is Map ? Map<String, dynamic>.from(rawAuthor) : null,
      ),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }
}
