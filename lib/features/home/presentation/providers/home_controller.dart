import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/home/data/services/home_service.dart';
import 'package:ocupa2_app/features/home/presentation/providers/home_state.dart';

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);

class HomeController extends Notifier<HomeState> {
  late final HomeService _homeService;

  @override
  HomeState build() {
    _homeService = HomeService();
    return const HomeState();
  }

  Future<void> load({bool force = false}) async {
    if (state.isLoading || (state.hasLoaded && !force)) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final newsFuture = _homeService.getNews();
      final videosFuture = _homeService.getVideos();

      final news = await newsFuture;
      final videos = await videosFuture;

      state = HomeState(hasLoaded: true, news: news, videos: videos);
    } on ApiException catch (error) {
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        errorMessage: error.message,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        errorMessage: 'No fue posible cargar el inicio.',
      );
    }
  }
}
