import '../models/payment/payment_order.dart';

/// Payment contract used by the app.
///
/// The current application is intentionally powered by
/// the mock repository. Replace that implementation only when a real
/// backend is available to create and verify SSLCommerz sessions.
abstract class PaymentRepository {
  Future<PaymentOrder> createPayment({
    required String userId,
    required CheckoutItem item,
  });

  Future<PaymentOrder> getPaymentStatus(String orderId);
}

class PaymentException implements Exception {
  const PaymentException(this.message);

  final String message;

  @override
  String toString() => message;
}
