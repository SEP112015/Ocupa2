import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ocupa2_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:ocupa2_app/features/home/data/models/news_item.dart';
import 'package:ocupa2_app/features/home/data/models/video_model.dart';
import 'package:ocupa2_app/features/home/presentation/providers/home_controller.dart';
import 'package:ocupa2_app/features/home/presentation/providers/home_state.dart';
import 'package:ocupa2_app/features/home/presentation/widgets/news_card.dart';
import 'package:ocupa2_app/features/home/presentation/widgets/video_card.dart';
import 'package:ocupa2_app/features/offers/presentation/screens/offers_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    Future.microtask(() => ref.read(homeControllerProvider.notifier).load());
  }

  void _openNews(NewsItem item) {
    context.push('/news-detail', extra: item);
  }

  void _openVideo(VideoModel video) {
    context.push('/video-detail', extra: video);
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeControllerProvider);
    final user = ref.watch(authControllerProvider).session?.user;

    final titles = ['Ocupa2', 'Ofertas', 'Noticias', 'Videos', 'Mi perfil'];

    return Scaffold(
      appBar: AppBar(title: Text(titles[_selectedIndex])),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _OverviewTab(
            state: homeState,
            firstName: user?.firstName ?? 'usuario',
            onRefresh: () =>
                ref.read(homeControllerProvider.notifier).load(force: true),
            onOpenNews: _openNews,
            onOpenVideo: _openVideo,
            onShowOffers: () => setState(() => _selectedIndex = 1),
            onShowNews: () => setState(() => _selectedIndex = 2),
            onShowVideos: () => setState(() => _selectedIndex = 3),
          ),
          const OffersScreen(),
          _NewsTab(
            state: homeState,
            onRefresh: () =>
                ref.read(homeControllerProvider.notifier).load(force: true),
            onOpenNews: _openNews,
          ),
          _VideosTab(
            state: homeState,
            onRefresh: () =>
                ref.read(homeControllerProvider.notifier).load(force: true),
            onOpenVideo: _openVideo,
          ),
          _ProfileTab(
            name: user?.fullName ?? user?.firstName ?? 'Usuario',
            email: user?.email ?? 'Correo no disponible',
            onOpenProfile: () => context.push('/profile-settings'),
            onOpenActivity: () => context.push('/my-activity'),
            onOpenExperiences: () => context.push('/experiences'),
            onOpenForum: () => context.push('/forum'),
            onOpenPayments: () => context.push('/payments'),
            onOpenAbout: () => context.push('/about'),
            onLogout: () async {
              await ref.read(authControllerProvider.notifier).logout();

              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline_rounded),
            selectedIcon: Icon(Icons.work_rounded),
            label: 'Ofertas',
          ),
          NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper_rounded),
            label: 'Noticias',
          ),
          NavigationDestination(
            icon: Icon(Icons.play_circle_outline_rounded),
            selectedIcon: Icon(Icons.play_circle_rounded),
            label: 'Videos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.state,
    required this.firstName,
    required this.onRefresh,
    required this.onOpenNews,
    required this.onOpenVideo,
    required this.onShowOffers,
    required this.onShowNews,
    required this.onShowVideos,
  });

  final HomeState state;
  final String firstName;
  final Future<void> Function() onRefresh;
  final ValueChanged<NewsItem> onOpenNews;
  final ValueChanged<VideoModel> onOpenVideo;
  final VoidCallback onShowOffers;
  final VoidCallback onShowNews;
  final VoidCallback onShowVideos;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text(
            'Hola, $firstName 👋',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Descubre oportunidades y contenido para impulsar tu vida laboral.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          _WelcomeSlider(onShowOffers: onShowOffers),
          if (state.isLoading && !state.hasLoaded) ...[
            const SizedBox(height: 32),
            const Center(child: CircularProgressIndicator()),
          ] else if (state.errorMessage != null &&
              state.news.isEmpty &&
              state.videos.isEmpty) ...[
            const SizedBox(height: 28),
            _ErrorPanel(message: state.errorMessage!, onRetry: onRefresh),
          ] else ...[
            const SizedBox(height: 28),
            _SectionHeader(title: 'Noticias recientes', onSeeAll: onShowNews),
            const SizedBox(height: 12),
            if (state.news.isEmpty)
              const _EmptyPanel(message: 'No hay noticias disponibles.')
            else
              SizedBox(
                height: 245,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.news.take(6).length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final item = state.news[index];
                    return NewsCard(
                      item: item,
                      compact: true,
                      onTap: () => onOpenNews(item),
                    );
                  },
                ),
              ),
            const SizedBox(height: 26),
            _SectionHeader(
              title: 'Videos recomendados',
              onSeeAll: onShowVideos,
            ),
            const SizedBox(height: 12),
            if (state.videos.isEmpty)
              const _EmptyPanel(message: 'No hay videos disponibles.')
            else
              SizedBox(
                height: 240,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.videos.take(6).length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final video = state.videos[index];
                    return VideoCard(
                      video: video,
                      compact: true,
                      onTap: () => onOpenVideo(video),
                    );
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _NewsTab extends StatelessWidget {
  const _NewsTab({
    required this.state,
    required this.onRefresh,
    required this.onOpenNews,
  });

  final HomeState state;
  final Future<void> Function() onRefresh;
  final ValueChanged<NewsItem> onOpenNews;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && !state.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: state.news.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                _EmptyPanel(
                  message: state.errorMessage ?? 'No hay noticias disponibles.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: state.news.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = state.news[index];
                return NewsCard(item: item, onTap: () => onOpenNews(item));
              },
            ),
    );
  }
}

class _VideosTab extends StatelessWidget {
  const _VideosTab({
    required this.state,
    required this.onRefresh,
    required this.onOpenVideo,
  });

  final HomeState state;
  final Future<void> Function() onRefresh;
  final ValueChanged<VideoModel> onOpenVideo;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && !state.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: state.videos.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                _EmptyPanel(
                  message: state.errorMessage ?? 'No hay videos disponibles.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: state.videos.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final video = state.videos[index];
                return VideoCard(video: video, onTap: () => onOpenVideo(video));
              },
            ),
    );
  }
}

class _WelcomeSlider extends StatefulWidget {
  const _WelcomeSlider({required this.onShowOffers});

  final VoidCallback onShowOffers;

  @override
  State<_WelcomeSlider> createState() => _WelcomeSliderState();
}

class _WelcomeSliderState extends State<_WelcomeSlider> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final slides = [
      _WelcomeSlideData(
        title: 'Tu próxima oportunidad puede estar cerca',
        message: 'Explora trabajos temporales y aplica desde la app.',
        icon: Icons.work_outline_rounded,
        background: colorScheme.primaryContainer,
        actionLabel: 'Ver ofertas',
      ),
      _WelcomeSlideData(
        title: 'Publica el trabajo que necesitas',
        message:
            'Define ubicación, pago, preguntas y encuentra al candidato ideal.',
        icon: Icons.add_business_outlined,
        background: colorScheme.secondaryContainer,
      ),
      _WelcomeSlideData(
        title: 'Construye tu experiencia',
        message:
            'Guarda experiencias, certificados y mantén el control de tus aplicaciones.',
        icon: Icons.workspace_premium_outlined,
        background: colorScheme.tertiaryContainer,
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _controller,
            itemCount: slides.length,
            onPageChanged: (value) => setState(() => _index = value),
            itemBuilder: (context, index) {
              final slide = slides[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: slide.background,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slide.title,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(slide.message),
                            if (slide.actionLabel != null) ...[
                              const SizedBox(height: 12),
                              FilledButton.tonalIcon(
                                onPressed: widget.onShowOffers,
                                icon: const Icon(Icons.search_rounded),
                                label: Text(slide.actionLabel!),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Icon(slide.icon, size: 54),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            slides.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _index == index ? 22 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: _index == index
                    ? colorScheme.primary
                    : colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomeSlideData {
  const _WelcomeSlideData({
    required this.title,
    required this.message,
    required this.icon,
    required this.background,
    this.actionLabel,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color background;
  final String? actionLabel;
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.name,
    required this.email,
    required this.onOpenProfile,
    required this.onOpenActivity,
    required this.onOpenExperiences,
    required this.onOpenForum,
    required this.onOpenPayments,
    required this.onOpenAbout,
    required this.onLogout,
  });

  final String name;
  final String email;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenActivity;
  final VoidCallback onOpenExperiences;
  final VoidCallback onOpenForum;
  final VoidCallback onOpenPayments;
  final VoidCallback onOpenAbout;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            name.isEmpty ? '?' : name[0].toUpperCase(),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          name,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 30),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Mi perfil'),
                subtitle: const Text('Datos personales y contraseña'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onOpenProfile,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.dashboard_customize_outlined),
                title: const Text('Mi actividad'),
                subtitle: const Text('Ofertas, aplicaciones y contratos'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onOpenActivity,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Experiencias y certificados'),
                subtitle: const Text('Experiencia laboral y constancias'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onOpenExperiences,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.forum_outlined),
                title: const Text('Foro de la comunidad'),
                subtitle: const Text('Temas y conversaciones de estudiantes'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onOpenForum,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Mis pagos'),
                subtitle: const Text('Historial de pagos de publicación'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onOpenPayments,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('Acerca de'),
                subtitle: const Text('Equipo de desarrollo y contacto'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onOpenAbout,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Cerrar sesión'),
                onTap: onLogout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onSeeAll});

  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        TextButton(onPressed: onSeeAll, child: const Text('Ver todo')),
      ],
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined, size: 42),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined, size: 42),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
