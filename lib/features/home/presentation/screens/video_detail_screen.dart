import 'package:flutter/material.dart';
import 'package:ocupa2_app/features/home/data/models/video_model.dart';
import 'package:ocupa2_app/features/home/presentation/widgets/network_image_box.dart';
import 'package:url_launcher/url_launcher.dart';

class VideoDetailScreen extends StatelessWidget {
  const VideoDetailScreen({required this.video, super.key});

  final VideoModel video;

  Future<void> _openVideo(BuildContext context) async {
    final uri = Uri.tryParse(video.url);

    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No fue posible abrir el video.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                NetworkImageBox(
                  imageUrl: video.thumbnail,
                  width: double.infinity,
                  height: 240,
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.68),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (video.description.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      video.description,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                  ],
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: video.url.isEmpty
                        ? null
                        : () => _openVideo(context),
                    icon: const Icon(Icons.smart_display_outlined),
                    label: const Text('Ver en YouTube'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
