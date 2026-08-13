import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ocupa2_app/features/offers/data/models/job_type_model.dart';
import 'package:ocupa2_app/features/offers/presentation/providers/offers_controller.dart';
import 'package:ocupa2_app/features/offers/presentation/widgets/offer_card.dart';

class OffersScreen extends ConsumerStatefulWidget {
  const OffersScreen({super.key});

  @override
  ConsumerState<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends ConsumerState<OffersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(offersControllerProvider.notifier).load());
  }

  Future<void> _showFilters() async {
    final controller = ref.read(offersControllerProvider.notifier);
    final current = ref.read(offersControllerProvider);

    String? jobTypeKey = current.selectedJobTypeKey;
    String? contractType = current.selectedContractType;

    final result = await showModalBottomSheet<_FilterResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filtrar ofertas',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      initialValue: jobTypeKey,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de trabajo',
                        prefixIcon: Icon(Icons.work_outline_rounded),
                      ),
                      items: current.jobTypes
                          .map(
                            (item) => DropdownMenuItem(
                              value: item.key,
                              child: Text(item.name),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        setModalState(() => jobTypeKey = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: contractType,
                      decoration: const InputDecoration(
                        labelText: 'Modalidad de contrato',
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'temporal',
                          child: Text('Temporal'),
                        ),
                        DropdownMenuItem(value: 'fijo', child: Text('Fijo')),
                        DropdownMenuItem(
                          value: 'horas',
                          child: Text('Por horas'),
                        ),
                      ],
                      onChanged: (value) {
                        setModalState(() => contractType = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(
                              context,
                              const _FilterResult(clear: true),
                            ),
                            child: const Text('Limpiar'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.pop(
                              context,
                              _FilterResult(
                                jobTypeKey: jobTypeKey,
                                contractType: contractType,
                              ),
                            ),
                            child: const Text('Aplicar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result == null) return;

    if (result.clear) {
      await controller.clearFilters();
      return;
    }

    if (result.jobTypeKey != current.selectedJobTypeKey) {
      await controller.setJobType(result.jobTypeKey);
    }

    final afterJobType = ref.read(offersControllerProvider);
    if (result.contractType != afterJobType.selectedContractType) {
      await controller.setContractType(result.contractType);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offersControllerProvider);
    final controller = ref.read(offersControllerProvider.notifier);

    if (state.isLoading && !state.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  state.hasFilters
                      ? '${state.offers.length} resultados filtrados'
                      : '${state.offers.length} ofertas disponibles',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Publicar oferta',
                onPressed: () async {
                  final created = await context.push<bool>('/publish-offer');
                  if (created == true && context.mounted) {
                    await controller.load(force: true);
                  }
                },
                icon: const Icon(Icons.add_business_rounded),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Mapa de ofertas',
                onPressed: () => context.push('/offers-map'),
                icon: const Icon(Icons.map_outlined),
              ),
              const SizedBox(width: 8),
              Badge(
                isLabelVisible: state.hasFilters,
                label: const Text('!'),
                child: IconButton.filledTonal(
                  tooltip: 'Filtros',
                  onPressed: state.jobTypes.isEmpty ? null : _showFilters,
                  icon: const Icon(Icons.tune_rounded),
                ),
              ),
            ],
          ),
        ),
        if (state.hasFilters)
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                if (state.selectedJobTypeKey != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InputChip(
                      label: Text(
                        _jobTypeLabel(
                          state.selectedJobTypeKey!,
                          state.jobTypes,
                        ),
                      ),
                      onDeleted: () => controller.setJobType(null),
                    ),
                  ),
                if (state.selectedContractType != null)
                  InputChip(
                    label: Text(_contractLabel(state.selectedContractType!)),
                    onDeleted: () => controller.setContractType(null),
                  ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.refreshOffers,
            child: state.offers.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 90),
                      Icon(
                        state.errorMessage == null
                            ? Icons.work_off_outlined
                            : Icons.cloud_off_outlined,
                        size: 56,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        state.errorMessage ??
                            'No encontramos ofertas con esos filtros.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      if (state.errorMessage != null)
                        FilledButton.tonal(
                          onPressed: controller.refreshOffers,
                          child: const Text('Reintentar'),
                        ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                    itemCount: state.offers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final offer = state.offers[index];

                      return OfferCard(
                        offer: offer,
                        isProcessingLike: state.processingLikeIds.contains(
                          offer.id,
                        ),
                        onTap: () =>
                            context.push('/offer-detail', extra: offer.id),
                        onLike: () async {
                          final message = await controller.toggleLike(offer.id);

                          if (message != null && context.mounted) {
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text(message)));
                          }
                        },
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  static String _jobTypeLabel(String key, List<JobTypeModel> jobTypes) {
    for (final item in jobTypes) {
      if (item.key == key) return item.name;
    }
    return key;
  }

  static String _contractLabel(String value) {
    return switch (value) {
      'fijo' => 'Fijo',
      'horas' => 'Por horas',
      _ => 'Temporal',
    };
  }
}

class _FilterResult {
  const _FilterResult({this.jobTypeKey, this.contractType, this.clear = false});

  final String? jobTypeKey;
  final String? contractType;
  final bool clear;
}
