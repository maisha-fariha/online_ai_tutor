import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/payment/payment_order.dart';
import '../repositories/mock_payment_repository.dart';
import '../repositories/payment_repository.dart';

class PaymentController extends ChangeNotifier {
  PaymentController({required PaymentRepository repository})
    : _repository = repository;

  final PaymentRepository _repository;

  /// Available when the app is running against [MockPaymentRepository].
  MockPaymentRepository? get mockRepository {
    final repository = _repository;
    return repository is MockPaymentRepository ? repository : null;
  }

  Timer? _statusPoller;

  PaymentOrder? order;
  bool isLoading = false;
  String? errorMessage;

  Future<PaymentOrder?> initiateCheckout({
    required String userId,
    required CheckoutItem item,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      order = await _repository.createPayment(userId: userId, item: item);
      return order;
    } on PaymentException catch (error) {
      errorMessage = error.message;
      return null;
    } catch (_) {
      errorMessage = 'Something went wrong while starting your payment.';
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void startStatusPolling() {
    _statusPoller?.cancel();
    _statusPoller = Timer.periodic(const Duration(seconds: 3), (_) {
      refreshStatus();
    });
  }

  Future<void> refreshStatus() async {
    final currentOrder = order;
    if (currentOrder == null || currentOrder.status.isFinal) return;
    try {
      order = await _repository.getPaymentStatus(currentOrder.orderId);
      if (order!.status.isFinal) _statusPoller?.cancel();
      notifyListeners();
    } on PaymentException catch (error) {
      errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      // A temporary network failure should not turn a pending gateway payment
      // into a failed order. The next polling attempt can recover.
    }
  }

  @override
  void dispose() {
    _statusPoller?.cancel();
    super.dispose();
  }
}
