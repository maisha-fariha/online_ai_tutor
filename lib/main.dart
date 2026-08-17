import 'package:flutter/material.dart';

import 'controllers/payment_controller.dart';
import 'models/payment/payment_order.dart';
import 'pages/checkout_page.dart';
import 'repositories/mock_payment_repository.dart';
import 'repositories/payment_repository.dart';
import 'utils/app_theme.dart';

void main() => runApp(const MyApp());

PaymentRepository createPaymentRepository() {
  return MockPaymentRepository();
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final PaymentController _paymentController;

  @override
  void initState() {
    super.initState();
    final repository = createPaymentRepository();
    _paymentController = PaymentController(repository: repository);
  }

  @override
  void dispose() {
    _paymentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tutorly',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: TutorHomePage(controller: _paymentController),
    );
  }
}

class TutorHomePage extends StatelessWidget {
  const TutorHomePage({super.key, required this.controller});

  final PaymentController controller;

  static const course = CheckoutItem(
    courseId: 'english-speaking-foundations',
    title: 'English Speaking Foundations',
    tutorName: 'Nusrat Jahan',
    packageName: '8 live classes • 4 weeks',
    amount: 2000,
  );

  void _openCheckout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckoutPage(controller: controller, item: course),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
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
                'Notifications',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              const _NotificationTile(
                icon: Icons.school_outlined,
                title: 'Welcome to Tutorly',
                subtitle: 'Explore the demo course and mock checkout.',
              ),
              const Divider(height: 28),
              const _NotificationTile(
                icon: Icons.science_outlined,
                title: 'Demo mode active',
                subtitle: 'All courses, payments, and results are mock data.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [_LogoMark(), SizedBox(width: 10), Text('Tutorly')],
        ),
        actions: [
          IconButton.filledTonal(
            onPressed: () => _showNotifications(context),
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Notifications',
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const _DemoModeNotice(),
          const SizedBox(height: 20),
          Text(
            'Learn with confidence',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Live classes with expert tutors, built around your goals.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          _FeaturedCourseCard(onTap: () => _openCheckout(context)),
          const SizedBox(height: 24),
          Text(
            'Why students love it',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: _BenefitTile(
                  icon: Icons.videocam_outlined,
                  title: 'Live classes',
                  subtitle: 'Learn face to face',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _BenefitTile(
                  icon: Icons.workspace_premium_outlined,
                  title: 'Top tutors',
                  subtitle: 'Trusted experts',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(11),
      ),
      child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
    );
  }
}

class _DemoModeNotice extends StatelessWidget {
  const _DemoModeNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7DF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF5DC97)),
      ),
      child: const Row(
        children: [
          Icon(Icons.science_outlined, color: Color(0xFF9A6700), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Demo payments are on — no real money will be charged.',
              style: TextStyle(
                color: Color(0xFF725000),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCourseCard extends StatelessWidget {
  const _FeaturedCourseCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1C2D5B), Color(0xFF3157D5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'MOST POPULAR',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'English Speaking\nFoundations',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Build confidence in every conversation with Nusrat Jahan.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            const Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                _CourseMeta(
                  icon: Icons.play_circle_outline,
                  label: '8 classes',
                ),
                _CourseMeta(
                  icon: Icons.calendar_today_outlined,
                  label: '4 weeks',
                ),
                _CourseMeta(icon: Icons.star_rounded, label: '4.9'),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Course fee',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '৳2,000',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: scheme.primary,
                    minimumSize: const Size(116, 48),
                  ),
                  child: const Text('View course'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseMeta extends StatelessWidget {
  const _CourseMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 17),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ],
    );
  }
}

class _BenefitTile extends StatelessWidget {
  const _BenefitTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 3),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
