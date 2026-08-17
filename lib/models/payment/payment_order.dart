enum PaymentStatus {
  pending,
  success,
  failed,
  cancelled,
  refunded;

  factory PaymentStatus.fromApi(String? value) {
    return PaymentStatus.values.firstWhere(
      (status) => status.name == (value ?? '').toLowerCase(),
      orElse: () => PaymentStatus.pending,
    );
  }

  String get label => name.toUpperCase();

  bool get isFinal => this != PaymentStatus.pending;
}

class PaymentOrder {
  const PaymentOrder({
    required this.orderId,
    required this.transactionId,
    required this.amount,
    required this.gatewayUrl,
    required this.status,
  });

  final String orderId;
  final String transactionId;
  final int amount;
  final String gatewayUrl;
  final PaymentStatus status;

  factory PaymentOrder.fromJson(Map<String, dynamic> json) {
    return PaymentOrder(
      orderId: json['orderId'] as String,
      transactionId: json['transactionId'] as String,
      amount: (json['amount'] as num).round(),
      gatewayUrl: (json['gatewayUrl'] as String?) ?? '',
      status: PaymentStatus.fromApi(json['status'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'orderId': orderId,
    'transactionId': transactionId,
    'amount': amount,
    'gatewayUrl': gatewayUrl,
    'status': status.label,
  };
}

class CheckoutItem {
  const CheckoutItem({
    required this.courseId,
    required this.title,
    required this.tutorName,
    required this.packageName,
    required this.amount,
  });

  final String courseId;
  final String title;
  final String tutorName;
  final String packageName;
  final int amount;
}
