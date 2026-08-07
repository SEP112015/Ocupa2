import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ocupa2_app/features/home/presentation/widgets/network_image_box.dart';
import 'package:ocupa2_app/features/offers/data/models/offer_model.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({
    required this.offer,
    required this.onTap,
    required this.onLike,
    required this.isProcessingLike,
    super.key,
  });

  final OfferModel offer;
  final VoidCallback onTap;
  final VoidCallback onLike;
  final bool isProcessingLike;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'es_DO',
      symbol: '${offer.payment.currency} ',
      decimalDigits: offer.payment.amount % 1 == 0 ? 0 : 2,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                NetworkImageBox(
                  imageUrl: offer.photo,
                  height: 180,
                  width: double.infinity,
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    color: Theme.of(context).colorScheme.surface,
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: IconButton(
                      tooltip: offer.likedByMe
                          ? 'Quitar de favoritos'
                          : 'Agregar a favoritos',
                      onPressed: isProcessingLike ? null : onLike,
                      icon: isProcessingLike
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              offer.likedByMe
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: offer.likedByMe
                                  ? Theme.of(context).colorScheme.error
                                  : null,
                            ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          offer.jobTypeName,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      _ContractChip(value: offer.contractType),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    offer.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _InfoItem(
                        icon: Icons.location_on_outlined,
                        text: offer.address.isEmpty
                            ? 'Ubicación no indicada'
                            : offer.address,
                      ),
                      _InfoItem(
                        icon: Icons.payments_outlined,
                        text: currency.format(offer.payment.amount),
                      ),
                      _InfoItem(
                        icon: Icons.favorite_border_rounded,
                        text: '${offer.likesCount}',
                      ),
                      _InfoItem(
                        icon: Icons.group_outlined,
                        text: '${offer.applicantsCount} aplicantes',
                      ),
                    ],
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

class _ContractChip extends StatelessWidget {
  const _ContractChip({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final label = switch (value) {
      'fijo' => 'Fijo',
      'horas' => 'Por horas',
      _ => 'Temporal',
    };

    return Chip(visualDensity: VisualDensity.compact, label: Text(label));
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 5),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
