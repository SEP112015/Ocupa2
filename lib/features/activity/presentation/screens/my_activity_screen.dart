import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/activity/data/models/contract_model.dart';
import 'package:ocupa2_app/features/activity/data/models/my_application_model.dart';
import 'package:ocupa2_app/features/activity/data/services/activity_service.dart';
import 'package:ocupa2_app/features/activity/presentation/screens/offer_candidates_screen.dart';
import 'package:ocupa2_app/features/offers/data/models/offer_model.dart';

class MyActivityScreen extends StatelessWidget {
  const MyActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mi actividad'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Mis ofertas'),
              Tab(text: 'Aplicaciones'),
              Tab(text: 'Contratos'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_MyOffersTab(), _MyApplicationsTab(), _ContractsTab()],
        ),
      ),
    );
  }
}

class _MyOffersTab extends StatefulWidget {
  const _MyOffersTab();

  @override
  State<_MyOffersTab> createState() => _MyOffersTabState();
}

class _MyOffersTabState extends State<_MyOffersTab> {
  final ActivityService _service = ActivityService();

  bool _loading = true;
  String? _error;
  List<OfferModel> _offers = const [];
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
      final offers = await _service.getMyOffers();
      if (!mounted) return;
      setState(() => _offers = offers);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No fue posible cargar tus ofertas.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deactivate(OfferModel offer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desactivar oferta'),
        content: Text(
          '¿Seguro que quieres desactivar la oferta de ${offer.jobTypeName}? '
          'Dejará de aceptar nuevas aplicaciones.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _processing.add(offer.id));
    try {
      await _service.deactivateOffer(offer.id);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Oferta desactivada.')));
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _processing.remove(offer.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _offers.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: _offers.isEmpty
          ? _EmptyList(
              icon: Icons.add_business_outlined,
              message: _error ?? 'Todavía no has publicado ofertas.',
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _offers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final offer = _offers[index];
                final processing = _processing.contains(offer.id);

                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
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
                            _StatusChip(value: offer.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          offer.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            _InfoLabel(
                              icon: Icons.people_outline_rounded,
                              text: '${offer.applicantsCount} candidatos',
                            ),
                            _InfoLabel(
                              icon: Icons.payments_outlined,
                              text: _money(offer.payment),
                            ),
                            _InfoLabel(
                              icon: Icons.location_on_outlined,
                              text: offer.address.isEmpty
                                  ? 'Sin dirección'
                                  : offer.address,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.tonalIcon(
                                onPressed: () async {
                                  await context.push(
                                    '/offer-candidates',
                                    extra: OfferCandidatesArgs(
                                      offerId: offer.id,
                                      offerTitle: offer.jobTypeName,
                                      suggestedSalary: offer.payment.amount,
                                      questionLabels: {
                                        for (final question in offer.questions)
                                          question.id: question.label,
                                      },
                                    ),
                                  );

                                  if (mounted) await _load();
                                },
                                icon: const Icon(Icons.groups_rounded),
                                label: Text(
                                  offer.applicantsCount == 1
                                      ? 'Ver candidato'
                                      : 'Ver candidatos',
                                ),
                              ),
                            ),
                            if (offer.status == 'published') ...[
                              const SizedBox(width: 8),
                              IconButton.outlined(
                                tooltip: 'Desactivar oferta',
                                onPressed: processing
                                    ? null
                                    : () => _deactivate(offer),
                                icon: processing
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.pause_circle_outline),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _MyApplicationsTab extends StatefulWidget {
  const _MyApplicationsTab();

  @override
  State<_MyApplicationsTab> createState() => _MyApplicationsTabState();
}

class _MyApplicationsTabState extends State<_MyApplicationsTab> {
  final ActivityService _service = ActivityService();

  bool _loading = true;
  String? _error;
  List<MyApplicationModel> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final items = await _service.getMyApplications();
      if (!mounted) return;
      setState(() => _items = items);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No fue posible cargar tus aplicaciones.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: _items.isEmpty
          ? _EmptyList(
              icon: Icons.assignment_outlined,
              message: _error ?? 'Todavía no has aplicado a ninguna oferta.',
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = _items[index];

                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: item.offer.id.isEmpty
                        ? null
                        : () => context.push(
                            '/offer-detail',
                            extra: item.offer.id,
                          ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.offer.jobTypeName,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              _StatusChip(value: item.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(item.comment),
                          const SizedBox(height: 10),
                          _InfoLabel(
                            icon: Icons.location_on_outlined,
                            text: item.offer.address,
                          ),
                          const SizedBox(height: 6),
                          _InfoLabel(
                            icon: Icons.payments_outlined,
                            text: _money(item.offer.payment),
                          ),
                          if (item.rating != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, size: 18),
                                const SizedBox(width: 4),
                                Text('Calificación: ${item.rating}/5'),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ContractsTab extends StatefulWidget {
  const _ContractsTab();

  @override
  State<_ContractsTab> createState() => _ContractsTabState();
}

class _ContractsTabState extends State<_ContractsTab> {
  final ActivityService _service = ActivityService();

  bool _loading = true;
  String? _error;
  List<ContractModel> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final items = await _service.getMyContracts();
      if (!mounted) return;
      setState(() => _items = items);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No fue posible cargar tus contratos.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: _items.isEmpty
          ? _EmptyList(
              icon: Icons.handshake_outlined,
              message:
                  _error ??
                  'Aún no tienes contratos. Se crearán al elegir un ganador.',
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final contract = _items[index];
                final otherParty = contract.myRole == 'contratante'
                    ? contract.contratado
                    : contract.contratante;

                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () async {
                      await context.push(
                        '/contract-detail',
                        extra: contract.id,
                      );
                      if (mounted) await _load();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  contract.jobTypeName,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              _StatusChip(value: contract.status),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _InfoLabel(
                            icon: Icons.person_outline_rounded,
                            text: otherParty?.nombre.isNotEmpty == true
                                ? otherParty!.nombre
                                : 'Otra parte no disponible',
                          ),
                          const SizedBox(height: 6),
                          _InfoLabel(
                            icon: Icons.badge_outlined,
                            text: contract.myRole == 'contratante'
                                ? 'Eres contratante'
                                : 'Eres contratado',
                          ),
                          if (contract.salary != null) ...[
                            const SizedBox(height: 6),
                            _InfoLabel(
                              icon: Icons.payments_outlined,
                              text:
                                  '${contract.currency} ${contract.salary!.toStringAsFixed(2)}',
                            ),
                          ],
                          if (contract.duration.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _InfoLabel(
                              icon: Icons.schedule_outlined,
                              text: contract.duration,
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.touch_app_outlined, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  contract.status == 'pending' &&
                                          contract.myRole == 'contratado'
                                      ? 'Abrir para aceptar o rechazar'
                                      : 'Abrir contrato',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      visualDensity: VisualDensity.compact,
      label: Text(_statusLabel(value)),
    );
  }
}

class _InfoLabel extends StatelessWidget {
  const _InfoLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width - 48,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 5),
          Flexible(child: Text(text)),
        ],
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 90),
        Icon(icon, size: 58),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
      ],
    );
  }
}

String _money(OfferPayment payment) {
  final amount = payment.amount == payment.amount.roundToDouble()
      ? payment.amount.toStringAsFixed(0)
      : payment.amount.toStringAsFixed(2);

  String suffix;
  if (payment.period == 'mensual') {
    suffix = '/mes';
  } else if (payment.period == 'hora' || payment.period == 'horas') {
    suffix = '/hora';
  } else if (payment.period == 'total') {
    suffix = ' total';
  } else {
    suffix = payment.period.isEmpty ? '' : ' ${payment.period}';
  }

  return '${payment.currency} $amount$suffix';
}

String _statusLabel(String status) {
  return switch (status) {
    'published' => 'Publicada',
    'inactive' => 'Inactiva',
    'applied' => 'Aplicada',
    'discarded' => 'Descartado',
    'finalist' => 'Finalista',
    'winner' => 'Ganador',
    'pending' => 'Pendiente',
    'active' => 'Activo',
    'rejected' => 'Rechazado',
    'cancelled' => 'Cancelado',
    _ => status.isEmpty ? 'Sin estado' : status,
  };
}
