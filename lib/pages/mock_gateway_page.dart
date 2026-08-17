import 'package:flutter/material.dart';

import '../models/payment/payment_order.dart';
import '../repositories/mock_payment_repository.dart';
import '../utils/app_theme.dart';

/// Fake SSLCommerz screen for local testing without a real gateway.
class MockGatewayPage extends StatefulWidget {
  const MockGatewayPage({
    super.key,
    required this.repository,
    required this.order,
  });

  final MockPaymentRepository repository;
  final PaymentOrder order;

  @override
  State<MockGatewayPage> createState() => _MockGatewayPageState();
}

class _MockGatewayPageState extends State<MockGatewayPage> {
  bool _submitting = false;

  Future<void> _finish(PaymentStatus status) async {
    setState(() => _submitting = true);
    try {
      await widget.repository.completePayment(
        orderId: widget.order.orderId,
        status: status,
      );
      if (mounted) Navigator.of(context).pop(status);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(error.toString()),
        ),
      );
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure payment'),
        automaticallyImplyLeading: !_submitting,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const _GatewayHeader(),
            const SizedBox(height: 22),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _DetailRow(
                      label: 'Amount to pay',
                      value: '৳${order.amount}',
                    ),
                    const Divider(height: 28),
                    _DetailRow(label: 'Order ID', value: order.orderId),
                    const Divider(height: 28),
                    _DetailRow(
                      label: 'Transaction ID',
                      value: order.transactionId,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const _DemoCallout(),
            const SizedBox(height: 28),
            Text(
              'Choose a test result',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'This simulates the result returned by SSLCommerz.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (_submitting)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 14),
                    Text('Verifying your payment…'),
                  ],
                ),
              )
            else ...[
              _OutcomeButton(
                icon: Icons.check_circle_outline_rounded,
                title: 'Successful payment',
                subtitle: 'Confirm enrollment and unlock the course',
                color: AppColors.success,
                onTap: () => _finish(PaymentStatus.success),
              ),
              const SizedBox(height: 12),
              _OutcomeButton(
                icon: Icons.error_outline_rounded,
                title: 'Failed payment',
                subtitle: 'Simulate a declined or unsuccessful payment',
                color: Theme.of(context).colorScheme.error,
                onTap: () => _finish(PaymentStatus.failed),
              ),
              const SizedBox(height: 12),
              _OutcomeButton(
                icon: Icons.close_rounded,
                title: 'Cancel payment',
                subtitle: 'Return without completing the transaction',
                color: const Color(0xFF7A849C),
                onTap: () => _finish(PaymentStatus.cancelled),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GatewayHeader extends StatelessWidget {
  const _GatewayHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0C7A64), Color(0xFF16A37E)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white24,
            child: Icon(Icons.lock_outline_rounded, color: Colors.white),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SSLCommerz',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Secure payment environment',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Icons.verified_user_outlined, color: Colors.white),
        ],
      ),
    );
  }
}

class _DemoCallout extends StatelessWidget {
  const _DemoCallout();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7DF),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFF5DC97)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.science_outlined, color: Color(0xFF9A6700), size: 21),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Demo gateway: no card, mobile wallet, or real money is used.',
              style: TextStyle(
                color: Color(0xFF725000),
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
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}

class _OutcomeButton extends StatelessWidget {
  const _OutcomeButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: Color(0xFFE3E6EE)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF98A0B5)),
            ],
          ),
        ),
      ),
    );
  }
}
