import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ocupa2_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends ConsumerStatefulWidget {
  const AboutScreen({super.key});

  @override
  ConsumerState<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends ConsumerState<AboutScreen> {
  static const _nameKey = 'about_developer_name';
  static const _matriculaKey = 'about_developer_matricula';
  static const _phoneKey = 'about_developer_phone';
  static const _telegramKey = 'about_developer_telegram';
  static const _photoPathKey = 'about_developer_photo_path';

  final _picker = ImagePicker();

  bool _loading = true;
  String _name = '';
  String _matricula = '2023-1063';
  String _phone = '';
  String _telegram = '';
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final user = ref.read(authControllerProvider).session?.user;

    if (!mounted) return;
    setState(() {
      _name = prefs.getString(_nameKey) ?? user?.fullName ?? 'Desarrollador';
      _matricula = prefs.getString(_matriculaKey) ?? '2023-1063';
      _phone = prefs.getString(_phoneKey) ?? '';
      _telegram = prefs.getString(_telegramKey) ?? '';
      _photoPath = prefs.getString(_photoPathKey);
      _loading = false;
    });
  }

  Future<void> _configure() async {
    final result = await showDialog<_DeveloperData>(
      context: context,
      builder: (context) => _DeveloperDataDialog(
        initialName: _name,
        initialMatricula: _matricula,
        initialPhone: _phone,
        initialTelegram: _telegram,
        initialPhotoPath: _photoPath,
        picker: _picker,
      ),
    );

    if (result == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, result.name);
    await prefs.setString(_matriculaKey, result.matricula);
    await prefs.setString(_phoneKey, result.phone);
    await prefs.setString(_telegramKey, result.telegram);

    if (result.photoPath == null || result.photoPath!.isEmpty) {
      await prefs.remove(_photoPathKey);
    } else {
      await prefs.setString(_photoPathKey, result.photoPath!);
    }

    if (!mounted) return;
    setState(() {
      _name = result.name;
      _matricula = result.matricula;
      _phone = result.phone;
      _telegram = result.telegram;
      _photoPath = result.photoPath;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Datos de desarrollo guardados.')),
    );
  }

  Future<void> _call() async {
    if (_phone.trim().isEmpty) return;
    final uri = Uri(scheme: 'tel', path: _phone.trim());
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No fue posible abrir el teléfono.')),
      );
    }
  }

  Future<void> _openTelegram() async {
    final username = _telegram.trim().replaceFirst(RegExp(r'^@'), '');
    if (username.isEmpty) return;

    final uri = Uri.https('t.me', '/$username');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No fue posible abrir Telegram.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final photoFile = _photoPath == null ? null : File(_photoPath!);
    final hasPhoto = photoFile != null && photoFile.existsSync();
    final telegramLabel = _telegram.trim().isEmpty
        ? 'Pendiente de configurar'
        : _telegram.trim().startsWith('@')
        ? _telegram.trim()
        : '@${_telegram.trim()}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Acerca de'),
        actions: [
          IconButton(
            tooltip: 'Configurar datos',
            onPressed: _configure,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        children: [
          Center(
            child: CircleAvatar(
              radius: 62,
              backgroundImage: hasPhoto ? FileImage(photoFile!) : null,
              child: hasPhoto
                  ? null
                  : const Icon(Icons.person_rounded, size: 62),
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
          const SizedBox(height: 4),
          Text(
            'Matrícula: $_matricula',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Teléfono'),
                  subtitle: Text(
                    _phone.trim().isEmpty
                        ? 'Pendiente de configurar'
                        : _phone.trim(),
                  ),
                  trailing: IconButton(
                    tooltip: 'Llamar',
                    onPressed: _phone.trim().isEmpty ? null : _call,
                    icon: const Icon(Icons.call_rounded),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.send_outlined),
                  title: const Text('Telegram'),
                  subtitle: Text(telegramLabel),
                  trailing: IconButton(
                    tooltip: 'Abrir Telegram',
                    onPressed: _telegram.trim().isEmpty ? null : _openTelegram,
                    icon: const Icon(Icons.open_in_new_rounded),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Icon(
                    Icons.work_history_outlined,
                    size: 42,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Ocupa2',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Aplicación móvil para publicar, explorar y gestionar trabajos temporales.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          if (!hasPhoto ||
              _phone.trim().isEmpty ||
              _telegram.trim().isEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Antes de la entrega, toca el lápiz y completa tu foto, teléfono y Telegram para que esta pantalla cumpla todos los datos requeridos.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeveloperData {
  const _DeveloperData({
    required this.name,
    required this.matricula,
    required this.phone,
    required this.telegram,
    this.photoPath,
  });

  final String name;
  final String matricula;
  final String phone;
  final String telegram;
  final String? photoPath;
}

class _DeveloperDataDialog extends StatefulWidget {
  const _DeveloperDataDialog({
    required this.initialName,
    required this.initialMatricula,
    required this.initialPhone,
    required this.initialTelegram,
    required this.initialPhotoPath,
    required this.picker,
  });

  final String initialName;
  final String initialMatricula;
  final String initialPhone;
  final String initialTelegram;
  final String? initialPhotoPath;
  final ImagePicker picker;

  @override
  State<_DeveloperDataDialog> createState() => _DeveloperDataDialogState();
}

class _DeveloperDataDialogState extends State<_DeveloperDataDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _matriculaController;
  late final TextEditingController _phoneController;
  late final TextEditingController _telegramController;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _matriculaController = TextEditingController(text: widget.initialMatricula);
    _phoneController = TextEditingController(text: widget.initialPhone);
    _telegramController = TextEditingController(text: widget.initialTelegram);
    _photoPath = widget.initialPhotoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _matriculaController.dispose();
    _phoneController.dispose();
    _telegramController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final image = await widget.picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (image == null || !mounted) return;
    setState(() => _photoPath = image.path);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _DeveloperData(
        name: _nameController.text.trim(),
        matricula: _matriculaController.text.trim(),
        phone: _phoneController.text.trim(),
        telegram: _telegramController.text.trim(),
        photoPath: _photoPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photoPath == null ? null : File(_photoPath!);
    final hasPhoto = photo != null && photo.existsSync();

    return AlertDialog(
      title: const Text('Datos de desarrollo'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundImage: hasPhoto ? FileImage(photo!) : null,
                  child: hasPhoto
                      ? null
                      : const Icon(Icons.person_rounded, size: 42),
                ),
                TextButton.icon(
                  onPressed: _pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Elegir foto'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Escribe tu nombre.'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _matriculaController,
                  decoration: const InputDecoration(labelText: 'Matrícula'),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Escribe tu matrícula.'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Escribe un teléfono.'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _telegramController,
                  decoration: const InputDecoration(
                    labelText: 'Usuario de Telegram',
                    hintText: '@usuario',
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Escribe tu usuario de Telegram.'
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}
