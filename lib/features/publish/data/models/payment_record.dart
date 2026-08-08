class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.status,
    required this.currency,
    this.amount,
    this.cardLast4,
    this.createdAt,
  });

  final String id;
  final String status;
  final String currency;
  final double? amount;
  final String? cardLast4;
  final DateTime? createdAt;

  bool get approved {
    final normalized = status.toLowerCase();
    return normalized == 'approved' ||
        normalized == 'succeeded' ||
        normalized == 'paid';
  }

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'] ?? json['total'] ?? json['value'];
    final rawCard =
        json['last4'] ??
        json['cardLast4'] ??
        (json['card'] is Map ? (json['card'] as Map)['last4'] : null);

    return PaymentRecord(
      id: json['id']?.toString() ?? '',
      status:
          json['status']?.toString() ??
          json['state']?.toString() ??
          'desconocido',
      currency: json['currency']?.toString() ?? 'USD',
      amount: _toDoubleOrNull(rawAmount),
      cardLast4: rawCard?.toString(),
      createdAt: DateTime.tryParse(
        (json['createdAt'] ?? json['date'] ?? '').toString(),
      ),
    );
  }

  static double? _toDoubleOrNull(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
