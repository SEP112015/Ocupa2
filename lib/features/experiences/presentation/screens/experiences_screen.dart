import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/experiences/data/models/experience_model.dart';
import 'package:ocupa2_app/features/experiences/data/services/experiences_service.dart';
import 'package:ocupa2_app/features/offers/data/models/job_type_model.dart';
import 'package:ocupa2_app/features/offers/data/services/offers_service.dart';

class ExperiencesScreen extends StatefulWidget {
  const ExperiencesScreen({super.key});

  @override
  State<ExperiencesScreen> createState() => _ExperiencesScreenState();
}

class _ExperiencesScreenState extends State<ExperiencesScreen> {
  final ExperiencesService _service = ExperiencesService();
  final OffersService _offersService = OffersService();

  bool _loading = true;
  String? _error;
  String? _deletingId;
  List<ExperienceModel> _experiences = const [];
  List<JobTypeModel> _jobTypes = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final results = await Future.wait<dynamic>([
        _service.getMyExperiences(),
        _offersService.getJobTypes(),
      ]);

      if (!mounted) return;

      setState(() {
        _experiences = results[0] as List<ExperienceModel>;
        _jobTypes = results[1] as List<JobTypeModel>;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No fue posible cargar tus experiencias.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAddExperience() async {
    final created = await context.push<bool>('/add-experience');
    if (created == true && mounted) {
      await _load();
    }
  }

  Future<void> _delete(ExperienceModel experience) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar experiencia'),
        content: Text(
          '¿Seguro que deseas eliminar "${experience.title}"? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deletingId = experience.id);

    try {
      await _service.deleteExperience(experience.id);
      if (!mounted) return;

      setState(() {
        _experiences = _experiences
            .where((item) => item.id != experience.id)
            .toList(growable: false);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Experiencia eliminada.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  String? _jobTypeName(String? key) {
    if (key == null || key.isEmpty) return null;

    for (final item in _jobTypes) {
      if (item.key == key) return item.name;
    }

    return key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Experiencias y certificados')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExperience,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Agregar'),
      ),
      body: _loading && _experiences.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _experiences.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 80),
                        Icon(
                          Icons.workspace_premium_outlined,
                          size: 72,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _error ?? 'Todavía no has agregado experiencias.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Agrega trabajos, prácticas o proyectos y adjunta un certificado si lo tienes.',
                          textAlign: TextAlign.center,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 18),
                          Center(
                            child: OutlinedButton.icon(
                              onPressed: _load,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Reintentar'),
                            ),
                          ),
                        ],
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _experiences.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = _experiences[index];
                        final jobType = item.jobTypeName ??
                            _jobTypeName(item.jobTypeKey);
                        final deleting = _deletingId == item.id;

                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Eliminar',
                                      onPressed: deleting
                                          ? null
                                          : () => _delete(item),
                                      icon: deleting
                                          ? const SizedBox.square(
                                              dimension: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.delete_outline_rounded,
                                            ),
                                    ),
                                  ],
                                ),
                                if (jobType != null && jobType.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Chip(
                                    avatar: const Icon(
                                      Icons.work_outline_rounded,
                                      size: 18,
                                    ),
                                    label: Text(jobType),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Text(item.description),
                                if (item.hasCertificate) ...[
                                  const SizedBox(height: 16),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: Image.network(
                                        item.certificateImage!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                          alignment: Alignment.center,
                                          child: const Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.broken_image_outlined,
                                                size: 38,
                                              ),
                                              SizedBox(height: 8),
                                              Text(
                                                'No se pudo mostrar el certificado',
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.verified_outlined,
                                        size: 18,
                                      ),
                                      SizedBox(width: 6),
                                      Text('Certificado adjunto'),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
