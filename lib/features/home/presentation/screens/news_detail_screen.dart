import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ocupa2_app/features/home/data/models/news_item.dart';
import 'package:ocupa2_app/features/home/presentation/widgets/network_image_box.dart';
import 'package:url_launcher/url_launcher.dart';

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({required this.item, super.key});

  final NewsItem item;

  Future<void> _openArticle(BuildContext context) async {
    final uri = Uri.tryParse(item.url);

    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No fue posible abrir el artículo.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText = item.date == null
        ? ''
        : DateFormat('dd/MM/yyyy').format(item.date!.toLocal());

    return Scaffold(
      appBar: AppBar(title: const Text('Noticia')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            NetworkImageBox(
              imageUrl: item.image,
              width: double.infinity,
              height: 240,
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    [
                      item.source,
                      dateText,
                    ].where((value) => value.isNotEmpty).join(' • '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 22),
                  Text(
                    item.summary.isEmpty
                        ? 'Este artículo no incluye un resumen disponible.'
                        : item.summary,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: item.url.isEmpty
                        ? null
                        : () => _openArticle(context),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Leer artículo original'),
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
