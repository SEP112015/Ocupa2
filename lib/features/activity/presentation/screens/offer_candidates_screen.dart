import 'package:flutter/material.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/activity/data/models/candidate_application_model.dart';
import 'package:ocupa2_app/features/activity/data/services/activity_service.dart';

class OfferCandidatesArgs {
  const OfferCandidatesArgs({
    required this.offerId,
    required this.offerTitle,
    required this.suggestedSalary,
    required this.questionLabels,
  });

  final String offerId;
  final String offerTitle;
  final double suggestedSalary;
  final Map<String, String> questionLabels;
}

class OfferCandidatesScreen extends StatefulWidget {
  const OfferCandidatesScreen({super.key, required this.args});

  final OfferCandidatesArgs args;

  @override
  State<OfferCandidatesScreen> createState() => _OfferCandidatesScreenState();
}

class _OfferCandidatesScreenState extends State<OfferCandidatesScreen> {
  final ActivityService _service = ActivityService();

  bool _loading = true;
  String? _error;
  List<CandidateApplicationModel> _items = const [];
  final Set<String> _processing = <String>{};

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
      final items = await _service.getOfferApplications(widget.args.offerId);
      if (!mounted) return;
      setState(() => _items = items);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No fue posible cargar los candidatos.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setRating(CandidateApplicationModel item, int rating) async {
    if (_processing.contains(item.id)) return;

    setState(() => _processing.add(item.id));
    try {
      await _service.updateApplication(applicationId: item.id, rating: rating);
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _processing.remove(item.id));
    }
  }

  Future<void> _setStatus(CandidateApplicationModel item, String status) async {
    if (_processing.contains(item.id)) return;

    if (status == 'winner') {
      final terms = await _showWinnerDialog(item);
      if (terms == null) return;

      setState(() => _processing.add(item.id));
      try {
        await _service.updateApplication(
          applicationId: item.id,
          status: 'winner',
          salary: terms.salary,
          startDate: terms.startDate,
          duration: terms.duration,
        );
        await _load();
        if (!mounted) return;
        _showMessage(
          terms.hasTerms
              ? 'Ganador seleccionado y contrato creado con términos.'
              : 'Ganador seleccionado. El contrato fue creado automáticamente.',
        );
      } on ApiException catch (error) {
        if (!mounted) return;
        _showMessage(error.message);
      } finally {
        if (mounted) setState(() => _processing.remove(item.id));
      }
      return;
    }

    final label = status == 'finalist' ? 'finalista' : 'descartado';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(status == 'finalist' ? 'Marcar finalista' : 'Descartar'),
        content: Text(
          '¿Quieres marcar a ${item.applicant.displayName} como $label?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _processing.add(item.id));
    try {
      await _service.updateApplication(applicationId: item.id, status: status);
      await _load();
      if (!mounted) return;
      _showMessage('Candidato actualizado.');
    } on ApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _processing.remove(item.id));
    }
  }

  Future<_WinnerTerms?> _showWinnerDialog(CandidateApplicationModel item) {
    return showDialog<_WinnerTerms>(
      context: context,
      builder: (dialogContext) => _WinnerDialog(
        candidateName: item.applicant.displayName,
        suggestedSalary: widget.args.suggestedSalary,
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Candidatos · ${widget.args.offerTitle}')),
      body: _loading && _items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _items.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(32),
                      children: [
                        const SizedBox(height: 90),
                        const Icon(Icons.groups_2_outlined, size: 60),
                        const SizedBox(height: 16),
                        Text(
                          _error ?? 'Esta oferta todavía no tiene candidatos.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: _items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return _CandidateCard(
                          item: item,
                          processing: _processing.contains(item.id),
                          onRating: (rating) => _setRating(item, rating),
                          questionLabels: widget.args.questionLabels,
                          onStatus: (status) => _setStatus(item, status),
                        );
                      },
                    ),
            ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({
    required this.item,
    required this.processing,
    required this.questionLabels,
    required this.onRating,
    required this.onStatus,
  });

  final CandidateApplicationModel item;
  final bool processing;
  final Map<String, String> questionLabels;
  final ValueChanged<int> onRating;
  final ValueChanged<String> onStatus;

  @override
  Widget build(BuildContext context) {
    final winner = item.status == 'winner';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(
                    item.applicant.displayName.isEmpty
                        ? '?'
                        : item.applicant.displayName[0].toUpperCase(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.applicant.displayName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        item.applicant.gender ?? 'Género no especificado',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Chip(label: Text(_statusLabel(item.status))),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Comentario',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(item.comment.isEmpty ? 'Sin comentario.' : item.comment),
            if (item.answers.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Respuestas',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              ...item.answers.map((answer) {
                final questionId = answer['questionId']?.toString() ?? '';
                final question =
                    questionLabels[questionId] ??
                    (questionId.isEmpty ? 'Pregunta' : questionId);
                final value = answer['value']?.toString() ?? '-';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $question: $value'),
                );
              }),
            ],
            const SizedBox(height: 14),
            Text(
              'Experiencias',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            if (item.experiences.isEmpty)
              const Text('Este candidato no ha registrado experiencias.')
            else
              ...item.experiences.map(
                (experience) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(Icons.workspace_premium_outlined),
                  title: Text(
                    experience.title.isEmpty ? 'Experiencia' : experience.title,
                  ),
                  subtitle: Text(experience.description),
                ),
              ),
            const Divider(height: 28),
            Text(
              'Calificación',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Row(
              children: List.generate(5, (index) {
                final value = index + 1;
                final selected = (item.rating ?? 0) >= value;
                return IconButton(
                  tooltip: '$value estrellas',
                  visualDensity: VisualDensity.compact,
                  onPressed: processing || winner
                      ? null
                      : () => onRating(value),
                  icon: Icon(
                    selected ? Icons.star_rounded : Icons.star_border_rounded,
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            if (processing)
              const Center(child: CircularProgressIndicator())
            else if (winner)
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.emoji_events_rounded),
                title: Text('Ganador seleccionado'),
                subtitle: Text('El contrato ya fue generado por la API.'),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: item.status == 'discarded'
                        ? null
                        : () => onStatus('discarded'),
                    icon: const Icon(Icons.person_remove_outlined),
                    label: const Text('Descartar'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: item.status == 'finalist'
                        ? null
                        : () => onStatus('finalist'),
                    icon: const Icon(Icons.star_outline_rounded),
                    label: const Text('Finalista'),
                  ),
                  FilledButton.icon(
                    onPressed: () => onStatus('winner'),
                    icon: const Icon(Icons.emoji_events_outlined),
                    label: const Text('Elegir ganador'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _WinnerDialog extends StatefulWidget {
  const _WinnerDialog({
    required this.candidateName,
    required this.suggestedSalary,
  });

  final String candidateName;
  final double suggestedSalary;

  @override
  State<_WinnerDialog> createState() => _WinnerDialogState();
}

class _WinnerDialogState extends State<_WinnerDialog> {
  late final TextEditingController _salaryController;
  late final TextEditingController _durationController;

  DateTime? _startDate;
  bool _includeTerms = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _salaryController = TextEditingController(
      text: widget.suggestedSalary > 0
          ? widget.suggestedSalary.toStringAsFixed(0)
          : '',
    );
    _durationController = TextEditingController();
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 3650)),
      initialDate: _startDate ?? now,
    );

    if (!mounted || picked == null) return;
    setState(() {
      _startDate = picked;
      _validationError = null;
    });
  }

  void _confirm() {
    if (!_includeTerms) {
      Navigator.of(context).pop(const _WinnerTerms());
      return;
    }

    final salary = double.tryParse(
      _salaryController.text.trim().replaceAll(',', '.'),
    );
    final duration = _durationController.text.trim();

    if (salary == null ||
        salary <= 0 ||
        _startDate == null ||
        duration.isEmpty) {
      setState(() {
        _validationError = 'Completa monto, fecha de inicio y duración.';
      });
      return;
    }

    Navigator.of(context).pop(
      _WinnerTerms(salary: salary, startDate: _startDate, duration: duration),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Elegir ganador'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.candidateName} será seleccionado como ganador. '
              'El backend creará un contrato automáticamente.',
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _includeTerms,
              title: const Text('Definir términos ahora'),
              subtitle: const Text(
                'También puedes fijarlos más adelante desde Contratos.',
              ),
              onChanged: (value) {
                setState(() {
                  _includeTerms = value == true;
                  _validationError = null;
                });
              },
            ),
            if (_includeTerms) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _salaryController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Salario / monto acordado',
                  prefixText: 'DOP ',
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(
                  _startDate == null
                      ? 'Fecha de inicio'
                      : _formatDate(_startDate!),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _pickStartDate,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _durationController,
                decoration: const InputDecoration(
                  labelText: 'Duración',
                  hintText: 'Ej. 3 meses',
                ),
              ),
            ],
            if (_validationError != null) ...[
              const SizedBox(height: 12),
              Text(
                _validationError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirm, child: const Text('Elegir ganador')),
      ],
    );
  }
}

class _WinnerTerms {
  const _WinnerTerms({this.salary, this.startDate, this.duration});

  final double? salary;
  final DateTime? startDate;
  final String? duration;

  bool get hasTerms =>
      salary != null && startDate != null && (duration?.isNotEmpty ?? false);
}

String _statusLabel(String status) {
  return switch (status) {
    'applied' => 'Aplicó',
    'discarded' => 'Descartado',
    'finalist' => 'Finalista',
    'winner' => 'Ganador',
    _ => status.isEmpty ? 'Sin estado' : status,
  };
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
