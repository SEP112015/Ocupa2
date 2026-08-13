import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String _name = 'Sebastián Escaño Pérez';
  static const String _matricula = '2023-1063';
  static const String _phoneDisplay = '849-342-7188';
  static const String _phoneUri = '+18493427188';
  static const String _telegram = '@SEP112015';
  static const String _telegramUsername = 'SEP112015';

  Future<void> _launch(
    BuildContext context,
    Uri uri,
    String errorMessage,
  ) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  Future<void> _call(BuildContext context) {
    return _launch(
      context,
      Uri(scheme: 'tel', path: _phoneUri),
      'No fue posible abrir la aplicación de teléfono.',
    );
  }

  Future<void> _openTelegram(BuildContext context) {
    return _launch(
      context,
      Uri.https('t.me', '/$_telegramUsername'),
      'No fue posible abrir Telegram.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary,
              ),
              child: const CircleAvatar(
                radius: 66,
                backgroundImage: AssetImage('assets/developer/sebastian.jpg'),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _name,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Matrícula: $_matricula',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Teléfono'),
                  subtitle: const Text(_phoneDisplay),
                  trailing: FilledButton.tonalIcon(
                    onPressed: () => _call(context),
                    icon: const Icon(Icons.call_rounded),
                    label: const Text('Llamar'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.send_outlined),
                  title: const Text('Telegram'),
                  subtitle: const Text(_telegram),
                  trailing: FilledButton.tonalIcon(
                    onPressed: () => _openTelegram(context),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Abrir'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.work_history_outlined,
                    size: 44,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ocupa2',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aplicación móvil para publicar, explorar y gestionar trabajos temporales, desarrollada como proyecto académico.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Desarrollado por $_name',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
