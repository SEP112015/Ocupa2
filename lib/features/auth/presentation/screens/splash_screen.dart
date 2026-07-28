import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ocupa2_app/features/auth/presentation/providers/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openNextScreen();
    });
  }

  Future<void> _openNextScreen() async {
    await ref.read(authControllerProvider.notifier).bootstrap();

    if (!mounted) return;

    final session = ref.read(authControllerProvider).session;

    if (session == null) {
      context.go('/login');
      return;
    }

    context.go(session.user.profileCompleted ? '/home' : '/complete-profile');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.work_outline_rounded, size: 72),
            SizedBox(height: 20),
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Preparando Ocupa2...'),
          ],
        ),
      ),
    );
  }
}
