import 'package:ocupa2_app/features/home/data/models/news_item.dart';
import 'package:ocupa2_app/features/home/data/models/video_model.dart';

class HomeState {
  const HomeState({
    this.isLoading = false,
    this.hasLoaded = false,
    this.news = const [],
    this.videos = const [],
    this.errorMessage,
  });

  final bool isLoading;
  final bool hasLoaded;
  final List<NewsItem> news;
  final List<VideoModel> videos;
  final String? errorMessage;

  HomeState copyWith({
    bool? isLoading,
    bool? hasLoaded,
    List<NewsItem>? news,
    List<VideoModel>? videos,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      news: news ?? this.news,
      videos: videos ?? this.videos,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
