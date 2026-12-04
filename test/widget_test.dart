import 'package:flutter_test/flutter_test.dart';
import 'package:nova_wallet/presentation/screens/qr/qr_payload.dart';

void main() {
  group('QrPayload', () {
    test('encodes and decodes a payment request', () {
      const payload = QrPayload(handle: '@ayesha', amount: 25);
      final decoded = QrPayload.tryParse(payload.encode());
      expect(decoded?.handle, '@ayesha');
      expect(decoded?.amount, 25);
    });

    test('rejects foreign QR codes', () {
      expect(QrPayload.tryParse('https://example.com'), isNull);
      expect(QrPayload.tryParse('novawallet://pay'), isNull);
    });
  });
}
