/// Encodes/decodes the payment QR format used by Nova Wallet:
/// `novawallet://pay?to=@handle&amount=12.50`
class QrPayload {
  const QrPayload({required this.handle, this.amount});

  final String handle;
  final double? amount;

  static const scheme = 'novawallet';

  String encode() => Uri(
        scheme: scheme,
        host: 'pay',
        queryParameters: {
          'to': handle,
          if (amount != null) 'amount': amount!.toStringAsFixed(2),
        },
      ).toString();

  static QrPayload? tryParse(String? raw) {
    if (raw == null) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != scheme || uri.host != 'pay') return null;
    final to = uri.queryParameters['to'];
    if (to == null || to.isEmpty) return null;
    return QrPayload(
      handle: to,
      amount: double.tryParse(uri.queryParameters['amount'] ?? ''),
    );
  }
}
