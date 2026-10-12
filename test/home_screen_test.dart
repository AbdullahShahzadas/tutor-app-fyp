import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_app_fyp/features/home/home_screen.dart';

void main() {
  testWidgets(
    'Home screen shows tagline and get-started button',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: HomeScreen()),
        ),
      );

      expect(find.text('Find a tutor. Book a lesson.'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
    },
  );
}
