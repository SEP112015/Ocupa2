import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ocupa2_app/features/offers/data/models/offer_question_model.dart';
import 'package:ocupa2_app/features/offers/presentation/providers/offers_controller.dart';

class ApplyOfferScreen extends ConsumerStatefulWidget {
  const ApplyOfferScreen({required this.offerId, super.key});

  final String offerId;

  @override
  ConsumerState<ApplyOfferScreen> createState() => _ApplyOfferScreenState();
}

class _ApplyOfferScreenState extends ConsumerState<ApplyOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  final Map<String, TextEditingController> _questionControllers = {};
  final Map<String, dynamic> _answers = {};
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    for (final controller in _questionControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(OfferQuestionModel question) {
    return _questionControllers.putIfAbsent(
      question.id,
      () => TextEditingController(),
    );
  }

  Future<void> _chooseDate(OfferQuestionModel question) async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDate: now,
    );

    if (selected == null) return;

    final apiDate = DateFormat('yyyy-MM-dd').format(selected);
    final visibleDate = DateFormat('dd/MM/yyyy').format(selected);

    setState(() {
      _answers[question.id] = apiDate;
      _controllerFor(question).text = visibleDate;
    });
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(offersControllerProvider.notifier);
    final offer = controller.findOffer(widget.offerId);
    if (offer == null) return;

    final answers = <Map<String, dynamic>>[];

    for (final question in offer.questions) {
      dynamic value;

      if (question.type == 'text') {
        value = _controllerFor(question).text.trim();
      } else {
        value = _answers[question.id];
      }

      if (value != null && value.toString().isNotEmpty) {
        answers.add({'questionId': question.id, 'value': value});
      }
    }

    setState(() => _isSubmitting = true);

    final errorMessage = await controller.applyToOffer(
      offerId: offer.id,
      comment: _commentController.text.trim(),
      answers: answers,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(Icons.check_circle_outline_rounded, size: 48),
          title: const Text('Aplicación enviada'),
          content: const Text(
            'Tu aplicación fue registrada correctamente. Podrás consultar '
            'su estado desde la sección de tus aplicaciones.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        );
      },
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final offer = ref
        .read(offersControllerProvider.notifier)
        .findOffer(widget.offerId);

    if (offer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Aplicar')),
        body: const Center(child: Text('La oferta no está disponible.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Aplicar a ${offer.jobTypeName}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              offer.jobTypeName,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(offer.address),
            const SizedBox(height: 24),
            TextFormField(
              controller: _commentController,
              minLines: 4,
              maxLines: 7,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: '¿Por qué te consideras apto?',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Explica brevemente por qué eres un buen candidato.';
                }
                return null;
              },
            ),
            if (offer.questions.isNotEmpty) ...[
              const SizedBox(height: 26),
              Text(
                'Preguntas de la oferta',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              ...offer.questions.map(_buildQuestion),
            ],
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(_isSubmitting ? 'Enviando...' : 'Enviar aplicación'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(OfferQuestionModel question) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: switch (question.type) {
        'date' => TextFormField(
          controller: _controllerFor(question),
          readOnly: true,
          onTap: () => _chooseDate(question),
          decoration: InputDecoration(
            labelText: question.label,
            suffixIcon: const Icon(Icons.calendar_month_outlined),
          ),
          validator: (value) {
            if (question.required && (value == null || value.trim().isEmpty)) {
              return 'Selecciona una fecha.';
            }
            return null;
          },
        ),
        'select' => DropdownButtonFormField<String>(
          initialValue: _answers[question.id]?.toString(),
          decoration: InputDecoration(labelText: question.label),
          items: question.options
              .map(
                (option) =>
                    DropdownMenuItem(value: option, child: Text(option)),
              )
              .toList(growable: false),
          onChanged: (value) {
            setState(() => _answers[question.id] = value);
          },
          validator: (value) {
            if (question.required && (value == null || value.isEmpty)) {
              return 'Selecciona una opción.';
            }
            return null;
          },
        ),
        'check' => FormField<bool>(
          initialValue: _answers[question.id] == true,
          validator: (value) {
            if (question.required && value != true) {
              return 'Debes marcar esta opción.';
            }
            return null;
          },
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(question.label),
                  value: field.value ?? false,
                  onChanged: (value) {
                    final checked = value ?? false;
                    field.didChange(checked);
                    setState(() => _answers[question.id] = checked);
                  },
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      field.errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        _ => TextFormField(
          controller: _controllerFor(question),
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: question.label),
          validator: (value) {
            if (question.required && (value == null || value.trim().isEmpty)) {
              return 'Este campo es obligatorio.';
            }
            return null;
          },
        ),
      },
    );
  }
}
