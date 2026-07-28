class NewsItem {
  const NewsItem({
    required this.title,
    required this.image,
    required this.summary,
    required this.url,
    required this.source,
    this.date,
  });

  final String title;
  final String image;
  final String summary;
  final DateTime? date;
  final String url;
  final String source;

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date']?.toString();

    return NewsItem(
      title: json['title']?.toString().trim() ?? '',
      image: json['image']?.toString().trim() ?? '',
      summary: json['summary']?.toString().trim() ?? '',
      date: rawDate == null ? null : DateTime.tryParse(rawDate),
      url: json['url']?.toString().trim() ?? '',
      source: json['source']?.toString().trim() ?? '',
    );
  }
}
