import 'dart:convert';
import 'dart:developer' as developer;

import '../models/payment/payment_order.dart';
import 'payment_repository.dart';

/// In-memory stand-in for the payment backend + SSLCommerz session.
///
/// Use while a real API is unavailable. Orders start as [PaymentStatus.pending]
/// and move to a final status only after [completePayment] is called from the
/// mock gateway screen (simulating IPN + backend verification).
class MockPaymentRepository implements PaymentRepository {
  MockPaymentRepository({
    this.networkDelay = const Duration(milliseconds: 700),
    this.enableLogging = true,
  });

  final Duration networkDelay;
  final bool enableLogging;
  final Map<String, PaymentOrder> _orders = {};
  int _sequence = 0;

  static const mockGatewayScheme = 'mock';
  static const mockGatewayHost = 'sslcommerz';

  static bool isMockGatewayUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri?.scheme == mockGatewayScheme && uri?.host == mockGatewayHost;
  }

  static String? orderIdFromGatewayUrl(String url) {
    return Uri.tryParse(url)?.queryParameters['orderId'];
  }

  @override
  Future<PaymentOrder> createPayment({
    required String userId,
    required CheckoutItem item,
  }) async {
    final request = {
      'userId': userId,
      'courseId': item.courseId,
      'title': item.title,
      'tutorName': item.tutorName,
      'packageName': item.packageName,
      'amount': item.amount,
      'currency': 'BDT',
    };
    _log('POST /payment/create', request: request);

    await Future<void>.delayed(networkDelay);
    _sequence += 1;
    final orderId = 'ORD-MOCK-$_sequence';
    final transactionId =
        'TXN-${DateTime.now().millisecondsSinceEpoch}-$_sequence';
    final order = PaymentOrder(
      orderId: orderId,
      transactionId: transactionId,
      amount: item.amount,
      gatewayUrl: '$mockGatewayScheme://$mockGatewayHost/pay?orderId=$orderId',
      status: PaymentStatus.pending,
    );
    _orders[orderId] = order;
    _log('POST /payment/create', response: order.toJson(), statusCode: 201);
    return order;
  }

  @override
  Future<PaymentOrder> getPaymentStatus(String orderId) async {
    _log('GET /payment/$orderId', request: {'orderId': orderId});

    await Future<void>.delayed(networkDelay);
    final order = _orders[orderId];
    if (order == null) {
      final error = {'message': 'Order $orderId was not found.'};
      _log('GET /payment/$orderId', response: error, statusCode: 404);
      throw PaymentException(error['message']!);
    }
    _log('GET /payment/$orderId', response: order.toJson(), statusCode: 200);
    return order;
  }

  /// Simulates SSLCommerz callback + backend verification.
  Future<PaymentOrder> completePayment({
    required String orderId,
    required PaymentStatus status,
  }) async {
    final request = {'orderId': orderId, 'status': status.label};
    _log('POST /payment/$orderId/complete', request: request);

    await Future<void>.delayed(networkDelay);
    final existing = _orders[orderId];
    if (existing == null) {
      final error = {'message': 'Order $orderId was not found.'};
      _log('POST /payment/$orderId/complete', response: error, statusCode: 404);
      throw PaymentException(error['message']!);
    }
    if (status == PaymentStatus.pending) {
      const error = {'message': 'Final status must not be pending.'};
      _log('POST /payment/$orderId/complete', response: error, statusCode: 400);
      throw PaymentException(error['message']!);
    }
    final updated = PaymentOrder(
      orderId: existing.orderId,
      transactionId: existing.transactionId,
      amount: existing.amount,
      gatewayUrl: existing.gatewayUrl,
      status: status,
    );
    _orders[orderId] = updated;
    _log(
      'POST /payment/$orderId/complete',
      response: updated.toJson(),
      statusCode: 200,
    );
    return updated;
  }

  void _log(
    String endpoint, {
    Map<String, dynamic>? request,
    Map<String, dynamic>? response,
    int? statusCode,
  }) {
    if (!enableLogging) return;

    final buffer = StringBuffer()
      ..writeln('──────── Mock API ────────')
      ..writeln(endpoint);
    if (request != null) {
      buffer
        ..writeln('REQUEST:')
        ..writeln(const JsonEncoder.withIndent('  ').convert(request));
    }
    if (response != null) {
      buffer
        ..writeln('RESPONSE${statusCode == null ? '' : ' [$statusCode]'}:')
        ..writeln(const JsonEncoder.withIndent('  ').convert(response));
    }
    buffer.write('─────────────────────────');

    final message = buffer.toString();
    developer.log(message, name: 'MockPaymentAPI');
    // Also print so it is easy to see in `flutter run` / IDE consoles.
    // ignore: avoid_print
    print(message);
  }
}
