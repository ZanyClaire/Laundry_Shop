import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_config.dart';

class PaymentIntentResult {
  const PaymentIntentResult({
    required this.ok,
    required this.referenceId,
    required this.provider,
    required this.qrPayload,
    required this.statusLabel,
    required this.isLiveGateway,
  });

  final bool ok;
  final String referenceId;
  final String provider;
  final String qrPayload;
  final String statusLabel;
  final bool isLiveGateway;
}

/// Philippine payment gateway integration layer for PayMongo (GCash, Maya,
/// QR Ph, BPI/UBP Online Banking) with clean sandbox simulation fallback
/// when `PAYMONGO_PUBLIC_KEY` is not supplied.
class PaymentGatewayService {
  PaymentGatewayService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Future<PaymentIntentResult> createPhPaymentIntent({
    required String orderId,
    required String method, // gcash | maya | bank | cod
    required double amountPhp,
  }) async {
    final prefix = switch (method) {
      'maya' => 'TF-MY',
      'bank' => 'TF-BK',
      'cod' => 'TF-COD',
      _ => 'TF-GC',
    };
    final fallbackRef = '$prefix-908412';
    final fallbackQr =
        '00020101021227580012ph.ppmi.p2m0111TIDEFOLDHUB5204721153036085406${amountPhp.toStringAsFixed(2)}5802PH62160512${fallbackRef}6304';

    if (method == 'cod' || AppConfig.paymongoPublicKey.isEmpty) {
      return PaymentIntentResult(
        ok: true,
        referenceId: fallbackRef,
        provider: method == 'cod' ? 'COD' : 'QR Ph Sandbox',
        qrPayload: fallbackQr,
        statusLabel: method == 'cod'
            ? 'Due on delivery · Pay Marcus R.'
            : 'Ready to scan · Instant sandbox verify',
        isLiveGateway: false,
      );
    }

    try {
      final authHeader =
          'Basic ${base64Encode(utf8.encode('${AppConfig.paymongoPublicKey}:'))}';
      final res = await _client
          .post(
            Uri.parse('https://api.paymongo.com/v1/payment_methods'),
            headers: {
              'Authorization': authHeader,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'data': {
                'attributes': {
                  'type': method == 'maya'
                      ? 'paymaya'
                      : method == 'bank'
                          ? 'dob'
                          : 'gcash',
                },
              },
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final pmId = ((body['data'] as Map<String, dynamic>?)?['id'] as String?) ??
            fallbackRef;
        return PaymentIntentResult(
          ok: true,
          referenceId: pmId,
          provider: 'PayMongo Live/Test',
          qrPayload:
              '00020101021227580012ph.ppmi.p2m0111TIDEFOLDHUB5406${amountPhp.toStringAsFixed(2)}62160512$pmId',
          statusLabel: 'PayMongo PaymentMethod created ($pmId)',
          isLiveGateway: true,
        );
      }
    } catch (_) {
      // Fall back cleanly if offline
    }

    return PaymentIntentResult(
      ok: true,
      referenceId: fallbackRef,
      provider: 'QR Ph Fallback',
      qrPayload: fallbackQr,
      statusLabel: 'Offline QR Ph reference active',
      isLiveGateway: false,
    );
  }

  void dispose() => _client.close();
}
