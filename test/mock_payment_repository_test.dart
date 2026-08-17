import 'package:flutter_test/flutter_test.dart';

import 'package:online_ai_tutor/models/payment/payment_order.dart';
import 'package:online_ai_tutor/repositories/mock_payment_repository.dart';

void main() {
  test('mock API creates a pending order and verifies success', () async {
    final repository = MockPaymentRepository(
      networkDelay: Duration.zero,
      enableLogging: false,
    );
    const item = CheckoutItem(
      courseId: 'english-speaking-foundations',
      title: 'English Speaking Foundations',
      tutorName: 'Nusrat Jahan',
      packageName: '8 live classes',
      amount: 2000,
    );

    final created = await repository.createPayment(
      userId: 'user-1',
      item: item,
    );

    expect(created.status, PaymentStatus.pending);
    expect(created.amount, 2000);
    expect(MockPaymentRepository.isMockGatewayUrl(created.gatewayUrl), isTrue);

    final pending = await repository.getPaymentStatus(created.orderId);
    expect(pending.status, PaymentStatus.pending);

    final verified = await repository.completePayment(
      orderId: created.orderId,
      status: PaymentStatus.success,
    );
    expect(verified.status, PaymentStatus.success);

    final polled = await repository.getPaymentStatus(created.orderId);
    expect(polled.status, PaymentStatus.success);
  });
}
