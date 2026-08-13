import 'package:ocupa2_app/features/about/presentation/screens/about_screen.dart';
import 'package:ocupa2_app/features/profile/presentation/screens/profile_settings_screen.dart';
import 'package:ocupa2_app/features/offers/presentation/screens/offers_map_screen.dart';
import 'package:ocupa2_app/features/activity/presentation/screens/my_activity_screen.dart';
import 'package:ocupa2_app/features/activity/presentation/screens/contract_detail_screen.dart';
import 'package:ocupa2_app/features/activity/presentation/screens/offer_candidates_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:ocupa2_app/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:ocupa2_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:ocupa2_app/features/auth/presentation/screens/login_screen.dart';
import 'package:ocupa2_app/features/auth/presentation/screens/register_screen.dart';
import 'package:ocupa2_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:ocupa2_app/features/experiences/presentation/screens/add_experience_screen.dart';
import 'package:ocupa2_app/features/experiences/presentation/screens/experiences_screen.dart';
import 'package:ocupa2_app/features/forum/presentation/screens/forum_screen.dart';
import 'package:ocupa2_app/features/forum/presentation/screens/forum_topic_detail_screen.dart';
import 'package:ocupa2_app/features/forum/presentation/screens/new_forum_topic_screen.dart';
import 'package:ocupa2_app/features/home/data/models/news_item.dart';
import 'package:ocupa2_app/features/home/data/models/video_model.dart';
import 'package:ocupa2_app/features/home/presentation/screens/home_screen.dart';
import 'package:ocupa2_app/features/home/presentation/screens/news_detail_screen.dart';
import 'package:ocupa2_app/features/home/presentation/screens/video_detail_screen.dart';
import 'package:ocupa2_app/features/offers/presentation/screens/apply_offer_screen.dart';
import 'package:ocupa2_app/features/offers/presentation/screens/offer_detail_screen.dart';
import 'package:ocupa2_app/features/publish/presentation/screens/payments_screen.dart';
import 'package:ocupa2_app/features/publish/presentation/screens/publish_offer_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/complete-profile',
      builder: (context, state) => const CompleteProfileScreen(),
    ),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/profile-settings',
      builder: (context, state) => const ProfileSettingsScreen(),
    ),
    GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
    GoRoute(
      path: '/offers-map',
      builder: (context, state) => const OffersMapScreen(),
    ),
    GoRoute(
      path: '/experiences',
      builder: (context, state) => const ExperiencesScreen(),
    ),
    GoRoute(
      path: '/add-experience',
      builder: (context, state) => const AddExperienceScreen(),
    ),

    GoRoute(
      path: '/forum',
      builder: (context, state) => const ForumScreen(),
    ),
    GoRoute(
      path: '/forum-new-topic',
      builder: (context, state) => const NewForumTopicScreen(),
    ),
    GoRoute(
      path: '/forum-topic-detail',
      builder: (context, state) {
        final topicId = state.extra;

        if (topicId is! String || topicId.isEmpty) {
          return const ForumScreen();
        }

        return ForumTopicDetailScreen(topicId: topicId);
      },
    ),

    GoRoute(
      path: '/publish-offer',
      builder: (context, state) => const PublishOfferScreen(),
    ),
    GoRoute(
      path: '/payments',
      builder: (context, state) => const PaymentsScreen(),
    ),
    GoRoute(
      path: '/my-activity',
      builder: (context, state) => const MyActivityScreen(),
    ),
    GoRoute(
      path: '/offer-candidates',
      builder: (context, state) {
        final args = state.extra;

        if (args is! OfferCandidatesArgs) {
          return const MyActivityScreen();
        }

        return OfferCandidatesScreen(args: args);
      },
    ),
    GoRoute(
      path: '/contract-detail',
      builder: (context, state) {
        final contractId = state.extra;

        if (contractId is! String || contractId.isEmpty) {
          return const MyActivityScreen();
        }

        return ContractDetailScreen(contractId: contractId);
      },
    ),

    GoRoute(
      path: '/offer-detail',
      builder: (context, state) {
        final offerId = state.extra;

        if (offerId is! String || offerId.isEmpty) {
          return const HomeScreen();
        }

        return OfferDetailScreen(offerId: offerId);
      },
    ),
    GoRoute(
      path: '/apply-offer',
      builder: (context, state) {
        final offerId = state.extra;

        if (offerId is! String || offerId.isEmpty) {
          return const HomeScreen();
        }

        return ApplyOfferScreen(offerId: offerId);
      },
    ),
    GoRoute(
      path: '/news-detail',
      builder: (context, state) {
        final item = state.extra;

        if (item is! NewsItem) {
          return const HomeScreen();
        }

        return NewsDetailScreen(item: item);
      },
    ),
    GoRoute(
      path: '/video-detail',
      builder: (context, state) {
        final video = state.extra;

        if (video is! VideoModel) {
          return const HomeScreen();
        }

        return VideoDetailScreen(video: video);
      },
    ),
  ],
);
