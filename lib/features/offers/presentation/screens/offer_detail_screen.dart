import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ocupa2_app/features/home/presentation/widgets/network_image_box.dart';
import 'package:ocupa2_app/features/offers/presentation/providers/offers_controller.dart';

class OfferDetailScreen extends ConsumerStatefulWidget {
  const OfferDetailScreen({required this.offerId, super.key});

  final String offerId;

  @override
  ConsumerState<OfferDetailScreen> createState() => _OfferDetailScreenState();
}

class _OfferDetailScreenState extends ConsumerState<OfferDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(offersControllerProvider.notifier)
          .refreshOffer(widget.offerId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offersControllerProvider);
    final controller = ref.read(offersControllerProvider.notifier);
    final offer = controller.findOffer(widget.offerId);

    if (offer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de oferta')),
        body: const Center(
          child: Text('No fue posible encontrar esta oferta.'),
        ),
      );
    }

    final currency = NumberFormat.currency(
      locale: 'es_DO',
      symbol: '${offer.payment.currency} ',
      decimalDigits: offer.payment.amount % 1 == 0 ? 0 : 2,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(offer.jobTypeName),
        actions: [
          IconButton(
            tooltip: offer.likedByMe
                ? 'Quitar de favoritos'
                : 'Agregar a favoritos',
            onPressed: state.processingLikeIds.contains(offer.id)
                ? null
                : () async {
                    final message = await controller.toggleLike(offer.id);

                    if (message != null && context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(message)));
                    }
                  },
            icon: state.processingLikeIds.contains(offer.id)
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    offer.likedByMe
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: FilledButton.icon(
          onPressed: offer.isPublished
              ? () => context.push('/apply-offer', extra: offer.id)
              : null,
          icon: const Icon(Icons.send_rounded),
          label: const Text('Aplicar a esta oferta'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          NetworkImageBox(
            imageUrl: offer.photo,
            height: 245,
            width: double.infinity,
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        offer.jobTypeName,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Chip(label: Text(_contractLabel(offer.contractType))),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  currency.format(offer.payment.amount),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (offer.payment.period.isNotEmpty)
                  Text('Pago ${_periodLabel(offer.payment.period)}'),
                const SizedBox(height: 22),
                _DetailRow(
                  icon: Icons.location_on_outlined,
                  title: 'Ubicación',
                  value: offer.address.isEmpty
                      ? 'No especificada'
                      : offer.address,
                ),
                if (offer.deadline != null)
                  _DetailRow(
                    icon: Icons.event_outlined,
                    title: 'Fecha límite',
                    value: DateFormat(
                      'dd/MM/yyyy',
                    ).format(offer.deadline!.toLocal()),
                  ),
                _DetailRow(
                  icon: Icons.group_outlined,
                  title: 'Aplicantes',
                  value: '${offer.applicantsCount}',
                ),
                _DetailRow(
                  icon: Icons.favorite_border_rounded,
                  title: 'Me gusta',
                  value: '${offer.likesCount}',
                ),
                const SizedBox(height: 22),
                Text(
                  'Descripción',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  offer.description.isEmpty
                      ? 'Sin descripción.'
                      : offer.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (offer.customAnswers.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Requisitos del oficio',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...offer.customAnswers.entries.map(
                    (entry) => _DetailRow(
                      icon: Icons.check_circle_outline_rounded,
                      title: _humanize(entry.key),
                      value: entry.value.toString(),
                    ),
                  ),
                ],
                if (offer.questions.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Preguntas para aplicar',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...offer.questions.map(
                    (question) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.help_outline_rounded),
                      title: Text(question.label),
                      subtitle: Text(
                        question.required ? 'Obligatoria' : 'Opcional',
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.privacy_tip_outlined),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'La identidad de quien publicó la oferta permanece '
                          'oculta. Solo se revela al aplicante seleccionado.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _contractLabel(String value) {
    return switch (value) {
      'fijo' => 'Fijo',
      'horas' => 'Por horas',
      _ => 'Temporal',
    };
  }

  static String _periodLabel(String value) {
    return switch (value) {
      'mensual' => 'mensual',
      'semanal' => 'semanal',
      'diario' => 'diario',
      'hora' => 'por hora',
      _ => 'total',
    };
  }

  static String _humanize(String value) {
    if (value.isEmpty) return value;
    final text = value.replaceAll('_', ' ');
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
