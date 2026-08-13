import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/activity/data/models/contract_model.dart';
import 'package:ocupa2_app/features/activity/data/services/activity_service.dart';

class ContractDetailScreen extends StatefulWidget {
  const ContractDetailScreen({super.key, required this.contractId});

  final String contractId;

  @override
  State<ContractDetailScreen> createState() => _ContractDetailScreenState();
}

class _ContractDetailScreenState extends State<ContractDetailScreen> {
  final ActivityService _service = ActivityService();
  final ImagePicker _picker = ImagePicker();

  ContractModel? _contract;
  bool _loading = true;
  bool _processing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_contract == null) {
      setState(() => _loading = true);
    }

    try {
      final contract = await _service.getContract(widget.contractId);
      if (!mounted) return;
      setState(() {
        _contract = contract;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No fue posible cargar el contrato.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _runAction(
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    if (_processing) return;
    setState(() => _processing = true);

    try {
      await action();
      await _load();
      if (!mounted) return;
      _showMessage(successMessage);
    } on ApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('No fue posible completar la operación.');
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _editTerms() async {
    final contract = _contract;
    if (contract == null) return;

    final result = await showDialog<_ContractTerms>(
      context: context,
      builder: (_) => _TermsDialog(contract: contract),
    );

    if (result == null) return;

    await _runAction(
      () => _service.updateContractTerms(
        contractId: contract.id,
        salary: result.salary,
        startDate: result.startDate,
        duration: result.duration,
      ),
      successMessage: 'Términos actualizados.',
    );
  }

  Future<void> _acceptContract() async {
    final contract = _contract;
    if (contract == null) return;

    final confirmed = await _confirm(
      title: 'Aceptar contrato',
      message:
          'Al aceptar, el contrato pasará a estado activo y podrán comentar y subir fotos del trabajo.',
      actionLabel: 'Aceptar',
    );

    if (!confirmed) return;

    await _runAction(
      () => _service.acceptContract(contract.id),
      successMessage: 'Contrato aceptado. Ya está activo.',
    );
  }

  Future<void> _rejectContract() async {
    final contract = _contract;
    if (contract == null) return;

    final confirmed = await _confirm(
      title: 'Rechazar contrato',
      message: 'Esta acción marcará el contrato como rechazado.',
      actionLabel: 'Rechazar',
    );

    if (!confirmed) return;

    await _runAction(
      () => _service.rejectContract(contract.id),
      successMessage: 'Contrato rechazado.',
    );
  }

  Future<void> _addComment() async {
    final contract = _contract;
    if (contract == null) return;

    final body = await showDialog<String>(
      context: context,
      builder: (_) => const _TextDialog(
        title: 'Nuevo comentario',
        hint: 'Escribe un comentario sobre el trabajo...',
        actionLabel: 'Publicar',
        minLines: 3,
      ),
    );

    if (body == null || body.trim().isEmpty) return;

    await _runAction(
      () => _service.addContractComment(contractId: contract.id, body: body),
      successMessage: 'Comentario agregado.',
    );
  }

  Future<void> _addPhoto() async {
    final contract = _contract;
    if (contract == null) return;

    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1800,
    );

    if (image == null || !mounted) return;

    final description = await showDialog<String>(
      context: context,
      builder: (_) => const _TextDialog(
        title: 'Descripción de la foto',
        hint: 'Ej.: Trabajo terminado en el área de cocina',
        actionLabel: 'Subir foto',
        minLines: 2,
      ),
    );

    if (description == null || description.trim().isEmpty) return;

    await _runAction(
      () => _service.addContractPhoto(
        contractId: contract.id,
        imagePath: image.path,
        description: description,
      ),
      successMessage: 'Foto agregada al contrato.',
    );
  }

  Future<void> _cancelContract() async {
    final contract = _contract;
    if (contract == null) return;

    final justification = await showDialog<String>(
      context: context,
      builder: (_) => const _TextDialog(
        title: 'Cancelar contrato',
        hint: 'Explica por qué se cancelará este contrato...',
        actionLabel: 'Cancelar contrato',
        minLines: 3,
      ),
    );

    if (justification == null || justification.trim().isEmpty) return;

    await _runAction(
      () => _service.cancelContract(
        contractId: contract.id,
        justification: justification,
      ),
      successMessage: 'Contrato cancelado.',
    );
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String actionLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(actionLabel),
          ),
        ],
      ),
    );

    return result == true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final contract = _contract;

    return Scaffold(
      appBar: AppBar(title: Text(contract?.jobTypeName ?? 'Contrato')),
      body: _loading && contract == null
          ? const Center(child: CircularProgressIndicator())
          : contract == null
          ? _ErrorState(
              message: _error ?? 'No fue posible cargar el contrato.',
              onRetry: _load,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _HeaderCard(contract: contract),
                  const SizedBox(height: 14),
                  _PartiesCard(contract: contract),
                  const SizedBox(height: 14),
                  _TermsCard(
                    contract: contract,
                    processing: _processing,
                    onEdit: contract.isPending && contract.isContratante
                        ? _editTerms
                        : null,
                  ),
                  if (contract.isPending && contract.isContratado) ...[
                    const SizedBox(height: 14),
                    _PendingDecisionCard(
                      contract: contract,
                      processing: _processing,
                      onAccept: _acceptContract,
                      onReject: _rejectContract,
                    ),
                  ],
                  if (contract.isActive) ...[
                    const SizedBox(height: 14),
                    _CommentsCard(
                      comments: contract.comments,
                      processing: _processing,
                      onAdd: _addComment,
                    ),
                    const SizedBox(height: 14),
                    _PhotosCard(
                      photos: contract.photos,
                      processing: _processing,
                      onAdd: _addPhoto,
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: _processing ? null : _cancelContract,
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Cancelar contrato'),
                    ),
                  ],
                  if (contract.isCancelled) ...[
                    const SizedBox(height: 14),
                    _CancelledCard(contract: contract),
                  ],
                  if (contract.isRejected) ...[
                    const SizedBox(height: 14),
                    const _MessageCard(
                      icon: Icons.block_outlined,
                      title: 'Contrato rechazado',
                      message:
                          'Este contrato fue rechazado y ya no admite acciones.',
                    ),
                  ],
                  if (contract.isPending && contract.isContratante) ...[
                    const SizedBox(height: 14),
                    const _MessageCard(
                      icon: Icons.hourglass_top_rounded,
                      title: 'Esperando respuesta',
                      message:
                          'El candidato debe entrar con su cuenta y aceptar o rechazar los términos.',
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.contract});

  final ContractModel contract;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              child: Icon(
                contract.isActive
                    ? Icons.handshake_rounded
                    : Icons.description_outlined,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contract.jobTypeName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contract.isContratante
                        ? 'Tu rol: Contratante'
                        : 'Tu rol: Contratado',
                  ),
                ],
              ),
            ),
            Chip(label: Text(_statusLabel(contract.status))),
          ],
        ),
      ),
    );
  }
}

class _PartiesCard extends StatelessWidget {
  const _PartiesCard({required this.contract});

  final ContractModel contract;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Participantes',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _PartyTile(
              icon: Icons.business_center_outlined,
              label: 'Contratante',
              party: contract.contratante,
            ),
            const Divider(),
            _PartyTile(
              icon: Icons.badge_outlined,
              label: 'Contratado',
              party: contract.contratado,
            ),
          ],
        ),
      ),
    );
  }
}

class _PartyTile extends StatelessWidget {
  const _PartyTile({
    required this.icon,
    required this.label,
    required this.party,
  });

  final IconData icon;
  final String label;
  final ContractPartyModel? party;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(
        party?.nombre.isNotEmpty == true ? party!.nombre : 'No disponible',
      ),
      subtitle: Text(party?.email.isNotEmpty == true ? party!.email : label),
      trailing: Text(label),
    );
  }
}

class _TermsCard extends StatelessWidget {
  const _TermsCard({
    required this.contract,
    required this.processing,
    required this.onEdit,
  });

  final ContractModel contract;
  final bool processing;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Términos del contrato',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (onEdit != null)
                  TextButton.icon(
                    onPressed: processing ? null : onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _InfoRow(
              icon: Icons.payments_outlined,
              label: 'Salario',
              value: contract.salary == null
                  ? 'Pendiente'
                  : '${contract.currency} ${_money(contract.salary!)}',
            ),
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Inicio',
              value: contract.startDate == null
                  ? 'Pendiente'
                  : _date(contract.startDate!),
            ),
            _InfoRow(
              icon: Icons.schedule_outlined,
              label: 'Duración',
              value: contract.duration.isEmpty
                  ? 'Pendiente'
                  : contract.duration,
            ),
            if (!contract.hasTerms && contract.isPending) ...[
              const SizedBox(height: 10),
              const Text(
                'El contratante debe completar salario, fecha de inicio y duración antes de que el contratado pueda aceptar.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PendingDecisionCard extends StatelessWidget {
  const _PendingDecisionCard({
    required this.contract,
    required this.processing,
    required this.onAccept,
    required this.onReject,
  });

  final ContractModel contract;
  final bool processing;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tu decisión',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              contract.hasTerms
                  ? 'Revisa los términos y acepta si estás de acuerdo.'
                  : 'El contratante todavía no ha completado todos los términos.',
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: processing ? null : onReject,
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Rechazar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: processing || !contract.hasTerms
                        ? null
                        : onAccept,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Aceptar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentsCard extends StatelessWidget {
  const _CommentsCard({
    required this.comments,
    required this.processing,
    required this.onAdd,
  });

  final List<ContractCommentModel> comments;
  final bool processing;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Comentarios (${comments.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Agregar comentario',
                  onPressed: processing ? null : onAdd,
                  icon: const Icon(Icons.add_comment_outlined),
                ),
              ],
            ),
            if (comments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Todavía no hay comentarios.'),
              )
            else
              ...comments.map(
                (comment) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    child: Icon(Icons.person_outline_rounded),
                  ),
                  title: Text(
                    comment.by?.nombre.isNotEmpty == true
                        ? comment.by!.nombre
                        : 'Participante',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(comment.body),
                      if (comment.createdAt != null)
                        Text(
                          _dateTime(comment.createdAt!),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PhotosCard extends StatelessWidget {
  const _PhotosCard({
    required this.photos,
    required this.processing,
    required this.onAdd,
  });

  final List<ContractPhotoModel> photos;
  final bool processing;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Fotos del trabajo (${photos.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Agregar foto',
                  onPressed: processing ? null : onAdd,
                  icon: const Icon(Icons.add_a_photo_outlined),
                ),
              ],
            ),
            if (photos.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Todavía no se han agregado fotos.'),
              )
            else
              ...photos.map(
                (photo) => Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(
                            photo.url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const ColoredBox(
                              color: Color(0x11000000),
                              child: Center(
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        photo.description.isEmpty
                            ? 'Sin descripción'
                            : photo.description,
                      ),
                      if (photo.by?.nombre.isNotEmpty == true ||
                          photo.createdAt != null)
                        Text(
                          [
                            if (photo.by?.nombre.isNotEmpty == true)
                              photo.by!.nombre,
                            if (photo.createdAt != null)
                              _dateTime(photo.createdAt!),
                          ].join(' · '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CancelledCard extends StatelessWidget {
  const _CancelledCard({required this.contract});

  final ContractModel contract;

  @override
  Widget build(BuildContext context) {
    return _MessageCard(
      icon: Icons.cancel_outlined,
      title: 'Contrato cancelado',
      message: [
        if (contract.cancelJustification != null) contract.cancelJustification!,
        if (contract.cancelledBy?.nombre.isNotEmpty == true)
          'Cancelado por ${contract.cancelledBy!.nombre}',
        if (contract.cancelledAt != null) _dateTime(contract.cancelledAt!),
      ].join('\n'),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(message),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 9),
          SizedBox(width: 76, child: Text(label)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 56),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsDialog extends StatefulWidget {
  const _TermsDialog({required this.contract});

  final ContractModel contract;

  @override
  State<_TermsDialog> createState() => _TermsDialogState();
}

class _TermsDialogState extends State<_TermsDialog> {
  late final TextEditingController _salaryController;
  late final TextEditingController _durationController;
  DateTime? _startDate;

  @override
  void initState() {
    super.initState();
    _salaryController = TextEditingController(
      text: widget.contract.salary?.toStringAsFixed(0) ?? '',
    );
    _durationController = TextEditingController(text: widget.contract.duration);
    _startDate = widget.contract.startDate;
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (selected != null && mounted) {
      setState(() => _startDate = selected);
    }
  }

  void _submit() {
    final salary = double.tryParse(
      _salaryController.text.trim().replaceAll(',', '.'),
    );
    final duration = _durationController.text.trim();

    if (salary == null || salary <= 0) {
      _message('Indica un salario válido.');
      return;
    }
    if (_startDate == null) {
      _message('Selecciona una fecha de inicio.');
      return;
    }
    if (duration.isEmpty) {
      _message('Indica la duración del contrato.');
      return;
    }

    Navigator.pop(
      context,
      _ContractTerms(
        salary: salary,
        startDate: _startDate!,
        duration: duration,
      ),
    );
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Términos del contrato'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _salaryController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Salario',
                prefixText: 'DOP ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _durationController,
              decoration: const InputDecoration(
                labelText: 'Duración',
                hintText: 'Ej.: 3 meses',
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fecha de inicio'),
              subtitle: Text(
                _startDate == null ? 'Seleccionar' : _date(_startDate!),
              ),
              trailing: const Icon(Icons.calendar_month_outlined),
              onTap: _selectDate,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.hint,
    required this.actionLabel,
    required this.minLines,
  });

  final String title;
  final String hint;
  final String actionLabel;
  final int minLines;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: widget.minLines,
        maxLines: 6,
        decoration: InputDecoration(hintText: widget.hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.actionLabel)),
      ],
    );
  }
}

class _ContractTerms {
  const _ContractTerms({
    required this.salary,
    required this.startDate,
    required this.duration,
  });

  final double salary;
  final DateTime startDate;
  final String duration;
}

String _statusLabel(String status) {
  return switch (status) {
    'pending' => 'Pendiente',
    'active' => 'Activo',
    'rejected' => 'Rechazado',
    'cancelled' => 'Cancelado',
    _ => status.isEmpty ? 'Sin estado' : status,
  };
}

String _money(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}

String _date(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$day/$month/${value.year}';
}

String _dateTime(DateTime value) {
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '${_date(value)} $hour:$minute';
}
