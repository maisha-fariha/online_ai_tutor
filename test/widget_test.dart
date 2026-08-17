import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:online_ai_tutor/main.dart';

void main() {
  testWidgets('student can complete the mock purchase and open mock learning', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());

    expect(find.textContaining('Demo payments are on'), findsOneWidget);
    expect(find.textContaining('English Speaking'), findsOneWidget);
    expect(find.text('View course'), findsOneWidget);

    await tester.tap(find.text('View course'));
    await tester.pumpAndSettle();

    expect(find.text('Review your order'), findsOneWidget);
    expect(find.text('Pay ৳2000 securely'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(Checkbox),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Pay ৳2000 securely'));
    await tester.pumpAndSettle();

    expect(find.text('Ready for payment'), findsOneWidget);
    await tester.tap(find.text('Continue to mock payment'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a test result'), findsOneWidget);
    await tester.tap(find.text('Successful payment'));
    await tester.pumpAndSettle();

    expect(find.text('You’re enrolled!'), findsOneWidget);
    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();

    expect(find.text('My learning'), findsOneWidget);
    expect(find.text('Class 1: Introduce yourself'), findsOneWidget);
  });
}
