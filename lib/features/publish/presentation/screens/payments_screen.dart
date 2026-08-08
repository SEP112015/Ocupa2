import 'package:flutter/material.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/publish/data/models/payment_record.dart';
import 'package:ocupa2_app/features/publish/data/services/publish_offer_service.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final _service = PublishOfferService();
  bool _loading = true;
  String? _error;
  List<PaymentRecord> _payments = const [];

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
      final payments = await _service.getMyPayments();
      if (!mounted) return;
      setState(() => _payments = payments);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No fue posible cargar tus pagos.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis pagos')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _payments.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 100),
                        Icon(
                          _error == null
                              ? Icons.receipt_long_outlined
                              : Icons.cloud_off_outlined,
                          size: 56,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _error ?? 'Todavía no tienes pagos registrados.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _payments.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final payment = _payments[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Icon(
                                payment.approved
                                    ? Icons.check_rounded
                                    : Icons.payments_outlined,
                              ),
                            ),
                            title: Text(
                              payment.amount == null
                                  ? 'Pago de publicación'
                                  : '${payment.amount!.toStringAsFixed(2)} ${payment.currency}',
                            ),
                            subtitle: Text(
                              [
                                'Estado: ${payment.status}',
                                if (payment.cardLast4 != null)
                                  'Tarjeta •••• ${payment.cardLast4}',
                                if (payment.createdAt != null)
                                  _formatDate(payment.createdAt!),
                              ].join('\n'),
                            ),
                            isThreeLine: payment.cardLast4 != null,
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }
}
