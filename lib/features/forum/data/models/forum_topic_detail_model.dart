import 'package:ocupa2_app/features/forum/data/models/forum_author_model.dart';
import 'package:ocupa2_app/features/forum/data/models/forum_comment_model.dart';

class ForumTopicDetailModel {
  const ForumTopicDetailModel({
    required this.id,
    required this.title,
    required this.description,
    required this.author,
    required this.commentsCount,
    required this.comments,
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
  final List<ForumCommentModel> comments;

  factory ForumTopicDetailModel.fromJson(Map<String, dynamic> json) {
    final rawAuthor = json['author'];
    final rawComments = json['comments'];
    final comments = rawComments is List
        ? rawComments
              .whereType<Map>()
              .map(
                (item) => ForumCommentModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <ForumCommentModel>[];

    return ForumTopicDetailModel(
      id: json['id']?.toString().trim() ?? '',
      title: json['title']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      author: ForumAuthorModel.fromJson(
        rawAuthor is Map ? Map<String, dynamic>.from(rawAuthor) : null,
      ),
      commentsCount: _toInt(json['commentsCount'], fallback: comments.length),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      lastActivityAt: DateTime.tryParse(
        json['lastActivityAt']?.toString() ?? '',
      ),
      comments: comments,
    );
  }

  static int _toInt(dynamic value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
