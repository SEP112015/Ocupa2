class VideoModel {
  const VideoModel({
    required this.id,
    required this.youtubeId,
    required this.url,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.order,
  });

  final String id;
  final String youtubeId;
  final String url;
  final String title;
  final String description;
  final String thumbnail;
  final int order;

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    final youtubeId = json['youtubeId']?.toString().trim() ?? '';
    final apiThumbnail = json['thumbnail']?.toString().trim() ?? '';

    return VideoModel(
      id: json['id']?.toString() ?? '',
      youtubeId: youtubeId,
      url: json['url']?.toString().trim() ?? '',
      title: json['title']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      thumbnail: apiThumbnail.isNotEmpty
          ? apiThumbnail
          : youtubeId.isEmpty
          ? ''
          : 'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg',
      order: _toInt(json['order']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
