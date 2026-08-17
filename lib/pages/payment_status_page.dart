import 'package:flutter/material.dart';

import '../controllers/payment_controller.dart';
import '../models/payment/payment_order.dart';
import '../repositories/mock_payment_repository.dart';
import '../utils/app_theme.dart';
import 'mock_gateway_page.dart';
import 'mock_learning_page.dart';

class PaymentStatusPage extends StatefulWidget {
  const PaymentStatusPage({super.key, required this.controller});

  final PaymentController controller;

  @override
  State<PaymentStatusPage> createState() => _PaymentStatusPageState();
}

class _PaymentStatusPageState extends State<PaymentStatusPage>
    with WidgetsBindingObserver {
  bool _openingGateway = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.startStatusPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.controller.refreshStatus();
  }

  Future<void> _openGateway() async {
    final order = widget.controller.order;
    final url = order?.gatewayUrl;
    if (order == null || url == null || url.isEmpty) return;

    setState(() => _openingGateway = true);
    try {
      final mockRepository = widget.controller.mockRepository;
      if (mockRepository == null ||
          !MockPaymentRepository.isMockGatewayUrl(url)) {
        throw StateError('The demo app only supports mock payment sessions.');
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              MockGatewayPage(repository: mockRepository, order: order),
        ),
      );
      await widget.controller.refreshStatus();
    } finally {
      if (mounted) setState(() => _openingGateway = false);
    }
  }

  void _handleDone(bool succeeded) {
    if (succeeded) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const MockLearningPage()),
        (route) => route.isFirst,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final order = widget.controller.order;
          if (order == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final visual = _StatusVisual.from(order.status, context);
          final pending = order.status == PaymentStatus.pending;
          final succeeded = order.status == PaymentStatus.success;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                _StatusHero(visual: visual),
                const SizedBox(height: 22),
                _PaymentDetails(order: order, visual: visual),
                const SizedBox(height: 16),
                if (pending) const _PendingNote(),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: pending && !_openingGateway
                      ? _openGateway
                      : pending
                      ? null
                      : () => _handleDone(succeeded),
                  icon: _openingGateway
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          pending
                              ? Icons.lock_outline_rounded
                              : succeeded
                              ? Icons.play_arrow_rounded
                              : Icons.refresh_rounded,
                        ),
                  label: Text(
                    _openingGateway
                        ? 'Opening secure payment…'
                        : pending
                        ? (widget.controller.mockRepository != null
                              ? 'Continue to mock payment'
                              : 'Mock payment unavailable')
                        : succeeded
                        ? 'Start learning'
                        : 'Try payment again',
                  ),
                ),
                if (pending) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: widget.controller.refreshStatus,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Refresh payment status'),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.visual});

  final _StatusVisual visual;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            color: visual.color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: visual.color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(visual.icon, size: 42, color: visual.color),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          visual.title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: Text(
            visual.message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}

class _PaymentDetails extends StatelessWidget {
  const _PaymentDetails({required this.order, required this.visual});

  final PaymentOrder order;
  final _StatusVisual visual;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Payment summary',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: visual.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status.label,
                    style: TextStyle(
                      color: visual.color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            _DetailRow(label: 'Amount', value: '৳${order.amount}'),
            const SizedBox(height: 15),
            _DetailRow(label: 'Transaction ID', value: order.transactionId),
            const SizedBox(height: 15),
            _DetailRow(label: 'Order ID', value: order.orderId),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _PendingNote extends StatelessWidget {
  const _PendingNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7DF),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Color(0xFF9A6700), size: 21),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Keep this screen open. Your status updates automatically after '
              'the payment is verified.',
              style: TextStyle(
                color: Color(0xFF725000),
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusVisual {
  const _StatusVisual({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;

  factory _StatusVisual.from(PaymentStatus status, BuildContext context) {
    return switch (status) {
      PaymentStatus.success => const _StatusVisual(
        icon: Icons.check_rounded,
        color: AppColors.success,
        title: 'You’re enrolled!',
        message:
            'Payment verified successfully. Your course is ready whenever you are.',
      ),
      PaymentStatus.failed => _StatusVisual(
        icon: Icons.close_rounded,
        color: Theme.of(context).colorScheme.error,
        title: 'Payment unsuccessful',
        message:
            'No charge was completed. Try again when you’re ready or choose another method.',
      ),
      PaymentStatus.cancelled => const _StatusVisual(
        icon: Icons.close_rounded,
        color: Color(0xFF7A849C),
        title: 'Payment cancelled',
        message:
            'Your order was not charged. You can return to checkout and try again.',
      ),
      PaymentStatus.refunded => const _StatusVisual(
        icon: Icons.keyboard_return_rounded,
        color: AppColors.primary,
        title: 'Payment refunded',
        message: 'Your refund has been recorded for this transaction.',
      ),
      PaymentStatus.pending => const _StatusVisual(
        icon: Icons.lock_clock_outlined,
        color: AppColors.warning,
        title: 'Ready for payment',
        message:
            'Continue to the secure payment page. We’ll confirm your enrollment automatically.',
      ),
    };
  }
}
