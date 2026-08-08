import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/offers/data/models/custom_field_model.dart';
import 'package:ocupa2_app/features/offers/data/models/job_type_model.dart';
import 'package:ocupa2_app/features/offers/data/services/offers_service.dart';
import 'package:ocupa2_app/features/offers/presentation/providers/offers_controller.dart';
import 'package:ocupa2_app/features/publish/data/services/publish_offer_service.dart';

class PublishOfferScreen extends ConsumerStatefulWidget {
  const PublishOfferScreen({super.key});

  @override
  ConsumerState<PublishOfferScreen> createState() => _PublishOfferScreenState();
}

class _PublishOfferScreenState extends ConsumerState<PublishOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _amountController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  final _offersService = OffersService();
  final _publishService = PublishOfferService();
  final _picker = ImagePicker();

  List<JobTypeModel> _jobTypes = const [];
  JobTypeModel? _jobType;
  String _contractType = 'temporal';
  DateTime? _deadline;
  XFile? _photo;
  final Map<String, dynamic> _customAnswers = {};
  final List<_DraftQuestion> _questions = [];

  bool _loadingJobTypes = true;
  bool _usingLocation = false;
  bool _submitting = false;
  String? _paymentId;
  String? _uploadedPhotoUrl;

  @override
  void initState() {
    super.initState();
    _loadJobTypes();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _addressController.dispose();
    _amountController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _loadJobTypes() async {
    try {
      final items = await _offersService.getJobTypes();
      if (!mounted) return;
      setState(() {
        _jobTypes = items;
        _loadingJobTypes = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingJobTypes = false);
      _showMessage('No fue posible cargar los tipos de trabajo.');
    }
  }

  Future<void> _pickPhoto() async {
    final selected = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (selected == null || !mounted) return;

    setState(() {
      _photo = selected;
      _uploadedPhotoUrl = null;
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _usingLocation = true);

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const ApiException(
          'Activa la ubicación del teléfono para obtener tus coordenadas.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const ApiException(
          'No hay permiso de ubicación. También puedes escribir latitud y longitud manualmente.',
        );
      }

      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;

      setState(() {
        _latController.text = position.latitude.toStringAsFixed(6);
        _lngController.text = position.longitude.toStringAsFixed(6);
      });
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('No fue posible obtener tu ubicación.');
    } finally {
      if (mounted) setState(() => _usingLocation = false);
    }
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 7)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
    );

    if (selected != null && mounted) {
      setState(() => _deadline = selected);
    }
  }

  Future<void> _addQuestion() async {
    final question = await showModalBottomSheet<_DraftQuestion>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _QuestionEditorSheet(),
    );

    if (question != null && mounted) {
      setState(() => _questions.add(question));
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    if (_jobType == null) {
      _showMessage('Selecciona el tipo de empleo.');
      return;
    }
    if (_photo == null) {
      _showMessage('Selecciona una foto del empleo.');
      return;
    }
    if (_deadline == null) {
      _showMessage('Selecciona la fecha límite para aplicar.');
      return;
    }
    if (!_validateCustomFields()) return;

    final lat = double.tryParse(_latController.text.replaceAll(',', '.'));
    final lng = double.tryParse(_lngController.text.replaceAll(',', '.'));
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));

    if (lat == null || lng == null) {
      _showMessage('Indica una latitud y longitud válidas.');
      return;
    }
    if (amount == null || amount <= 0) {
      _showMessage('Indica un pago válido para el trabajo.');
      return;
    }

    setState(() => _submitting = true);

    try {
      if (_uploadedPhotoUrl == null) {
        _uploadedPhotoUrl = await _publishService.uploadImage(_photo!.path);
      }

      if (_paymentId == null) {
        if (!mounted) return;
        final card = await showModalBottomSheet<_CardData>(
          context: context,
          isScrollControlled: true,
          isDismissible: false,
          enableDrag: false,
          builder: (_) => const _PaymentSheet(),
        );

        if (card == null) return;

        _paymentId = await _publishService.createPublicationPayment(
          cardNumber: card.number,
          cvv: card.cvv,
          expMonth: card.month,
          expYear: card.year,
          cardholder: card.holder,
        );
      }

      await _publishService.createOffer(
        jobTypeKey: _jobType!.key,
        contractType: _contractType,
        description: _descriptionController.text,
        address: _addressController.text,
        photoUrl: _uploadedPhotoUrl!,
        paymentId: _paymentId!,
        lat: lat,
        lng: lng,
        workPaymentAmount: amount,
        workPaymentPeriod: _periodForContract(_contractType),
        deadline: _deadline!,
        customAnswers: Map<String, dynamic>.from(_customAnswers),
        questions: _questions.map((item) => item.toJson()).toList(),
      );

      await ref.read(offersControllerProvider.notifier).load(force: true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Oferta publicada correctamente.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('No fue posible publicar la oferta.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  bool _validateCustomFields() {
    final fields = _jobType?.customFields ?? const <CustomFieldModel>[];

    for (final field in fields.where((item) => item.required)) {
      final value = _customAnswers[field.key];
      final missing =
          value == null ||
          (value is String && value.trim().isEmpty) ||
          (field.type == 'check' && value != true);
      if (missing) {
        _showMessage('Completa el campo “${field.label}”.');
        return false;
      }
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publicar oferta')),
      body: _loadingJobTypes
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                children: [
                  _SectionCard(
                    title: 'Trabajo',
                    child: Column(
                      children: [
                        DropdownButtonFormField<JobTypeModel>(
                          initialValue: _jobType,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de empleo',
                            prefixIcon: Icon(Icons.work_outline_rounded),
                          ),
                          items: _jobTypes
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _jobType = value;
                              _customAnswers.clear();
                            });
                          },
                          validator: (value) => value == null
                              ? 'Selecciona un tipo de empleo'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _contractType,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de contrato',
                            prefixIcon: Icon(Icons.description_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'temporal',
                              child: Text('Temporal'),
                            ),
                            DropdownMenuItem(
                              value: 'fijo',
                              child: Text('Fijo'),
                            ),
                            DropdownMenuItem(
                              value: 'horas',
                              child: Text('Por horas'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _contractType = value);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descriptionController,
                          minLines: 4,
                          maxLines: 7,
                          decoration: const InputDecoration(
                            labelText: 'Descripción del trabajo',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) =>
                              value == null || value.trim().length < 10
                              ? 'Escribe una descripción de al menos 10 caracteres'
                              : null,
                        ),
                      ],
                    ),
                  ),
                  if (_jobType?.customFields.isNotEmpty == true) ...[
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Datos del oficio',
                      child: Column(
                        children: _jobType!.customFields
                            .map(_buildCustomField)
                            .toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _SectionCard(
                    title: 'Ubicación',
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            labelText: 'Dirección',
                            prefixIcon: Icon(Icons.place_outlined),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Escribe la dirección'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _latController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      signed: true,
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Latitud',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _lngController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      signed: true,
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Longitud',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _usingLocation
                                ? null
                                : _useCurrentLocation,
                            icon: _usingLocation
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.my_location_rounded),
                            label: const Text('Usar mi ubicación actual'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SectionCard(
                    title: 'Pago y fecha',
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Pago del trabajo (DOP)',
                            helperText:
                                'Se mostrará como ${_periodLabel(_periodForContract(_contractType))}.',
                            prefixIcon: const Icon(Icons.payments_outlined),
                          ),
                          validator: (value) {
                            final amount = double.tryParse(
                              (value ?? '').replaceAll(',', '.'),
                            );
                            return amount == null || amount <= 0
                                ? 'Indica un monto válido'
                                : null;
                          },
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_outlined),
                          title: const Text('Fecha límite para aplicar'),
                          subtitle: Text(
                            _deadline == null
                                ? 'No seleccionada'
                                : _displayDate(_deadline!),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: _pickDeadline,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SectionCard(
                    title: 'Foto obligatoria',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_photo != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.image_outlined),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _photo!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Icon(Icons.check_circle_outline_rounded),
                              ],
                            ),
                          ),
                        OutlinedButton.icon(
                          onPressed: _pickPhoto,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(
                            _photo == null
                                ? 'Seleccionar foto'
                                : 'Cambiar foto',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SectionCard(
                    title: 'Preguntas adicionales',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_questions.isEmpty)
                          const Text(
                            'Son opcionales. Puedes pedir información adicional a los candidatos.',
                          ),
                        ..._questions.asMap().entries.map((entry) {
                          final question = entry.value;
                          return Card.outlined(
                            child: ListTile(
                              title: Text(question.label),
                              subtitle: Text(
                                '${_questionTypeLabel(question.type)}${question.required ? ' · obligatoria' : ''}',
                              ),
                              trailing: IconButton(
                                onPressed: () => setState(
                                  () => _questions.removeAt(entry.key),
                                ),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _addQuestion,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Agregar pregunta'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.credit_card_rounded),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _paymentId == null
                                  ? 'Al publicar se cobrará 1.00 USD mediante la pasarela de prueba de Ocupa2.'
                                  : 'El pago de publicación ya fue aprobado. Si necesitas reintentar, no volveremos a cobrar mientras permanezcas en esta pantalla.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: _submitting ? null : _submit,
          icon: _submitting
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.publish_rounded),
          label: Text(_submitting ? 'Publicando...' : 'Pagar 1 USD y publicar'),
        ),
      ),
    );
  }

  Widget _buildCustomField(CustomFieldModel field) {
    final bottomPadding = const EdgeInsets.only(bottom: 12);

    switch (field.type) {
      case 'select':
        return Padding(
          padding: bottomPadding,
          child: DropdownButtonFormField<String>(
            initialValue: _customAnswers[field.key]?.toString(),
            decoration: InputDecoration(
              labelText: '${field.label}${field.required ? ' *' : ''}',
            ),
            items: field.options
                .map(
                  (option) =>
                      DropdownMenuItem(value: option, child: Text(option)),
                )
                .toList(),
            onChanged: (value) => _customAnswers[field.key] = value,
          ),
        );
      case 'check':
        return Padding(
          padding: bottomPadding,
          child: CheckboxListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text('${field.label}${field.required ? ' *' : ''}'),
            value: _customAnswers[field.key] == true,
            onChanged: (value) {
              setState(() => _customAnswers[field.key] = value == true);
            },
          ),
        );
      case 'date':
        return Padding(
          padding: bottomPadding,
          child: _DynamicDateField(
            label: '${field.label}${field.required ? ' *' : ''}',
            onChanged: (value) => _customAnswers[field.key] = value,
          ),
        );
      case 'number':
        return Padding(
          padding: bottomPadding,
          child: TextFormField(
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: '${field.label}${field.required ? ' *' : ''}',
            ),
            onChanged: (value) {
              _customAnswers[field.key] =
                  double.tryParse(value.replaceAll(',', '.')) ?? value;
            },
          ),
        );
      default:
        return Padding(
          padding: bottomPadding,
          child: TextFormField(
            decoration: InputDecoration(
              labelText: '${field.label}${field.required ? ' *' : ''}',
            ),
            onChanged: (value) => _customAnswers[field.key] = value,
          ),
        );
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  static String _periodForContract(String contractType) {
    return switch (contractType) {
      'fijo' => 'mensual',
      'horas' => 'hora',
      _ => 'total',
    };
  }

  static String _periodLabel(String period) {
    return switch (period) {
      'mensual' => 'pago mensual',
      'hora' => 'pago por hora',
      _ => 'pago total',
    };
  }

  static String _displayDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  static String _questionTypeLabel(String value) {
    return switch (value) {
      'date' => 'Fecha',
      'select' => 'Selección',
      'check' => 'Casilla',
      _ => 'Texto',
    };
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _DraftQuestion {
  const _DraftQuestion({
    required this.label,
    required this.type,
    required this.required,
    required this.options,
  });

  final String label;
  final String type;
  final bool required;
  final List<String> options;

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'type': type,
      'required': required,
      if (type == 'select') 'options': options,
    };
  }
}

class _QuestionEditorSheet extends StatefulWidget {
  const _QuestionEditorSheet();

  @override
  State<_QuestionEditorSheet> createState() => _QuestionEditorSheetState();
}

class _QuestionEditorSheetState extends State<_QuestionEditorSheet> {
  final _labelController = TextEditingController();
  final _optionsController = TextEditingController();
  String _type = 'text';
  bool _required = false;

  @override
  void dispose() {
    _labelController.dispose();
    _optionsController.dispose();
    super.dispose();
  }

  void _save() {
    final label = _labelController.text.trim();
    if (label.isEmpty) return;

    final options = _optionsController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);

    if (_type == 'select' && options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos una opción.')),
      );
      return;
    }

    Navigator.pop(
      context,
      _DraftQuestion(
        label: label,
        type: _type,
        required: _required,
        options: options,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Nueva pregunta',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(labelText: 'Pregunta'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: const [
                DropdownMenuItem(value: 'text', child: Text('Texto')),
                DropdownMenuItem(value: 'date', child: Text('Fecha')),
                DropdownMenuItem(value: 'select', child: Text('Selección')),
                DropdownMenuItem(value: 'check', child: Text('Casilla')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            if (_type == 'select') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _optionsController,
                decoration: const InputDecoration(
                  labelText: 'Opciones separadas por coma',
                  hintText: 'Sí, No, Tal vez',
                ),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Respuesta obligatoria'),
              value: _required,
              onChanged: (value) => setState(() => _required = value),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: const Text('Agregar pregunta'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DynamicDateField extends StatefulWidget {
  const _DynamicDateField({required this.label, required this.onChanged});

  final String label;
  final ValueChanged<String> onChanged;

  @override
  State<_DynamicDateField> createState() => _DynamicDateFieldState();
}

class _DynamicDateFieldState extends State<_DynamicDateField> {
  DateTime? _value;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final now = DateTime.now();
        final selected = await showDatePicker(
          context: context,
          initialDate: _value ?? now,
          firstDate: DateTime(1950),
          lastDate: DateTime(now.year + 10),
        );
        if (selected == null || !mounted) return;

        setState(() => _value = selected);
        final month = selected.month.toString().padLeft(2, '0');
        final day = selected.day.toString().padLeft(2, '0');
        widget.onChanged('${selected.year}-$month-$day');
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: widget.label),
        child: Text(
          _value == null
              ? 'Seleccionar fecha'
              : '${_value!.day.toString().padLeft(2, '0')}/${_value!.month.toString().padLeft(2, '0')}/${_value!.year}',
        ),
      ),
    );
  }
}

class _CardData {
  const _CardData({
    required this.number,
    required this.cvv,
    required this.month,
    required this.year,
    required this.holder,
  });

  final String number;
  final String cvv;
  final int month;
  final int year;
  final String holder;
}

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet();

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController(text: '4242424242424242');
  final _cvvController = TextEditingController(text: '123');
  final _monthController = TextEditingController(text: '12');
  final _yearController = TextEditingController(text: '2030');
  final _holderController = TextEditingController();

  @override
  void dispose() {
    _numberController.dispose();
    _cvvController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    _holderController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      _CardData(
        number: _numberController.text,
        cvv: _cvvController.text,
        month: int.parse(_monthController.text),
        year: int.parse(_yearController.text),
        holder: _holderController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pago de publicación · 1.00 USD',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pasarela simulada. La tarjeta 4242 4242 4242 4242 es aprobada por la API.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _numberController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Número de tarjeta',
                    prefixIcon: Icon(Icons.credit_card_rounded),
                  ),
                  validator: (value) {
                    final clean = (value ?? '').replaceAll(' ', '');
                    return clean.length < 15
                        ? 'Número de tarjeta inválido'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _holderController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del titular (opcional)',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _monthController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(labelText: 'Mes'),
                        validator: (value) {
                          final month = int.tryParse(value ?? '');
                          return month == null || month < 1 || month > 12
                              ? 'Mes inválido'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _yearController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(labelText: 'Año'),
                        validator: (value) {
                          final year = int.tryParse(value ?? '');
                          return year == null || year < DateTime.now().year
                              ? 'Año inválido'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _cvvController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(labelText: 'CVV'),
                        validator: (value) =>
                            (value ?? '').length < 3 ? 'CVV inválido' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _continue,
                  icon: const Icon(Icons.lock_outline_rounded),
                  label: const Text('Confirmar pago'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
