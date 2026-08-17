import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class MockLearningPage extends StatefulWidget {
  const MockLearningPage({super.key});

  @override
  State<MockLearningPage> createState() => _MockLearningPageState();
}

class _MockLearningPageState extends State<MockLearningPage> {
  bool _lessonStarted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My learning'),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Back to home',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7DF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.science_outlined, color: Color(0xFF9A6700)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Demo course access — all lessons and progress are mock data.',
                    style: TextStyle(
                      color: Color(0xFF725000),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'English Speaking Foundations',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'with Nusrat Jahan · 8 live classes',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          _ProgressCard(lessonStarted: _lessonStarted),
          const SizedBox(height: 22),
          Text(
            'Continue learning',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      _lessonStarted
                          ? Icons.play_circle_fill_rounded
                          : Icons.play_circle_outline_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Class 1: Introduce yourself',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _lessonStarted
                              ? 'Lesson started · mock progress saved'
                              : '25 min · Available now',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    onPressed: _startLesson,
                    icon: Icon(
                      _lessonStarted
                          ? Icons.replay_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    tooltip: 'Start lesson',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startLesson() {
    setState(() => _lessonStarted = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Mock lesson started. Your demo progress was saved.'),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.lessonStarted});

  final bool lessonStarted;

  @override
  Widget build(BuildContext context) {
    final progress = lessonStarted ? 0.12 : 0.0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1C2D5B), AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lessonStarted ? 'Great start!' : 'Your learning journey starts now',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            lessonStarted
                ? 'You have begun your first demo class.'
                : 'Start Class 1 to record mock progress.',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).round()}% complete',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
