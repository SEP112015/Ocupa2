import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/experiences/data/services/experiences_service.dart';
import 'package:ocupa2_app/features/offers/data/models/job_type_model.dart';
import 'package:ocupa2_app/features/offers/data/services/offers_service.dart';

class AddExperienceScreen extends StatefulWidget {
  const AddExperienceScreen({super.key});

  @override
  State<AddExperienceScreen> createState() => _AddExperienceScreenState();
}

class _AddExperienceScreenState extends State<AddExperienceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();
  final _service = ExperiencesService();
  final _offersService = OffersService();

  bool _loadingJobTypes = true;
  bool _saving = false;
  String? _selectedJobTypeKey;
  XFile? _certificate;
  List<JobTypeModel> _jobTypes = const [];

  @override
  void initState() {
    super.initState();
    _loadJobTypes();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadJobTypes() async {
    try {
      final items = await _offersService.getJobTypes();
      if (!mounted) return;
      setState(() => _jobTypes = items);
    } catch (_) {
      // El oficio es opcional, por lo que el formulario puede continuar.
    } finally {
      if (mounted) setState(() => _loadingJobTypes = false);
    }
  }

  Future<void> _pickCertificate() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 1800,
    );

    if (picked != null && mounted) {
      setState(() => _certificate = picked);
    }
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      String? certificateUrl;

      if (_certificate != null) {
        certificateUrl = await _service.uploadCertificate(_certificate!.path);
      }

      await _service.createExperience(
        title: _titleController.text,
        description: _descriptionController.text,
        jobTypeKey: _selectedJobTypeKey,
        certificateImage: certificateUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Experiencia agregada correctamente.')),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No fue posible guardar la experiencia.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar experiencia')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  hintText: 'Ej. Ayudante de electricista',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Escribe un título para la experiencia.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 7,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Describe qué hiciste y qué experiencia obtuviste.',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Describe la experiencia.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedJobTypeKey,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Tipo de trabajo (opcional)',
                  prefixIcon: _loadingJobTypes
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : const Icon(Icons.work_outline_rounded),
                ),
                items: _jobTypes
                    .map(
                      (item) => DropdownMenuItem<String>(
                        value: item.key,
                        child: Text(item.name),
                      ),
                    )
                    .toList(growable: false),
                onChanged: _loadingJobTypes
                    ? null
                    : (value) => setState(() => _selectedJobTypeKey = value),
              ),
              const SizedBox(height: 22),
              Text(
                'Certificado (opcional)',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Puedes adjuntar una foto de un certificado, diploma o constancia relacionada con esta experiencia.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              if (_certificate != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.file(
                      File(_certificate!.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton.icon(
                onPressed: _saving ? null : _pickCertificate,
                icon: const Icon(Icons.image_outlined),
                label: Text(
                  _certificate == null
                      ? 'Seleccionar certificado'
                      : 'Cambiar certificado',
                ),
              ),
              if (_certificate != null)
                TextButton.icon(
                  onPressed: _saving
                      ? null
                      : () => setState(() => _certificate = null),
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Quitar certificado'),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_saving ? 'Guardando...' : 'Guardar experiencia'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
