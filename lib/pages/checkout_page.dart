import 'package:flutter/material.dart';

import '../controllers/payment_controller.dart';
import '../models/payment/payment_order.dart';
import '../utils/app_theme.dart';
import 'payment_status_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.controller, required this.item});

  final PaymentController controller;
  final CheckoutItem item;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _acceptedTerms = false;
  String _selectedMethod = 'bKash';

  Future<void> _pay() async {
    final order = await widget.controller.initiateCheckout(
      userId: 'current-user-id',
      item: widget.item,
    );
    if (!mounted) return;
    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            widget.controller.errorMessage ?? 'Unable to start payment.',
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentStatusPage(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const _CheckoutProgress(),
                  const SizedBox(height: 26),
                  Text(
                    'Review your order',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Check the details before continuing to payment.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  _OrderCard(item: item),
                  const SizedBox(height: 22),
                  _PaymentMethodsCard(
                    selectedMethod: _selectedMethod,
                    onSelected: (method) =>
                        setState(() => _selectedMethod = method),
                  ),
                  const SizedBox(height: 16),
                  const _SecurityNotice(),
                  const SizedBox(height: 12),
                  _TermsTile(
                    value: _acceptedTerms,
                    onChanged: (value) =>
                        setState(() => _acceptedTerms = value),
                    onShowPolicy: _showPurchasePolicy,
                  ),
                ],
              ),
            ),
            _CheckoutBar(
              amount: item.amount,
              loading: widget.controller.isLoading,
              enabled: _acceptedTerms,
              onPay: _pay,
            ),
          ],
        ),
      ),
    );
  }

  void _showPurchasePolicy() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Demo purchase policy',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                'This app uses mock courses and a mock payment API. No money '
                'is charged, no card details are collected, and every payment '
                'result is only a test scenario.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Got it'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckoutProgress extends StatelessWidget {
  const _CheckoutProgress();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        _step(primary, Icons.shopping_bag_outlined, 'Order', true),
        _line(primary),
        _step(primary, Icons.account_balance_wallet_outlined, 'Payment', true),
        _line(const Color(0xFFD9DDE8)),
        _step(const Color(0xFF98A0B5), Icons.check_rounded, 'Done', false),
      ],
    );
  }

  Widget _line(Color color) => Expanded(
    child: Container(
      height: 2,
      margin: const EdgeInsets.only(bottom: 21),
      color: color,
    ),
  );

  Widget _step(Color color, IconData icon, String label, bool active) {
    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: active ? color : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(icon, size: 18, color: active ? Colors.white : color),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: active ? AppColors.navy : color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.item});

  final CheckoutItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1C2D5B), AppColors.primary],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.record_voice_over_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.packageName,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Tutor: ${item.tutorName}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            _priceRow(context, 'Course price', '৳${item.amount}'),
            const SizedBox(height: 10),
            _priceRow(context, 'Discount', '৳0', muted: true),
            const Divider(height: 28),
            _priceRow(context, 'Total payable', '৳${item.amount}', total: true),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(
    BuildContext context,
    String label,
    String value, {
    bool muted = false,
    bool total = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: total
                ? Theme.of(context).textTheme.titleMedium
                : Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            color: muted
                ? AppColors.success
                : total
                ? Theme.of(context).colorScheme.primary
                : AppColors.navy,
            fontSize: total ? 21 : 14,
            fontWeight: total ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodsCard extends StatelessWidget {
  const _PaymentMethodsCard({
    required this.selectedMethod,
    required this.onSelected,
  });

  final String selectedMethod;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Text(
                  'Pay your way',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Choose a mock payment method for this demo checkout.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const ['bKash', 'Nagad', 'Visa', 'Mastercard']
                  .map(
                    (method) => _MethodChip(
                      label: method,
                      selected: method == selectedMethod,
                      onTap: () => onSelected(method),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : const Color(0xFFF5F6FA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : const Color(0xFFE4E7EF),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : AppColors.navy,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SecurityNotice extends StatelessWidget {
  const _SecurityNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7F1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: AppColors.success, size: 22),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Demo checkout only. No payment details are collected and '
              'course access is granted only after mock verification.',
              style: TextStyle(
                color: Color(0xFF28624C),
                fontSize: 13,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermsTile extends StatelessWidget {
  const _TermsTile({
    required this.value,
    required this.onChanged,
    required this.onShowPolicy,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onShowPolicy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Checkbox(value: value, onChanged: (next) => onChanged(next ?? false)),
          const SizedBox(width: 4),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: Theme.of(context).textTheme.bodyMedium,
                children: [
                  const TextSpan(text: 'I agree to the '),
                  WidgetSpan(
                    child: InkWell(
                      onTap: onShowPolicy,
                      child: const Text(
                        'purchase terms and refund policy',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    required this.amount,
    required this.loading,
    required this.enabled,
    required this.onPay,
  });

  final int amount;
  final bool loading;
  final bool enabled;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE7E9F1))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total', style: Theme.of(context).textTheme.bodyMedium),
                  Text(
                    '৳$amount',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: enabled && !loading ? onPay : null,
                icon: loading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.lock_outline_rounded, size: 19),
                label: Text(loading ? 'Preparing…' : 'Pay ৳$amount securely'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
