import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_app_fyp/features/tutor/profile_setup_screen.dart';

void main() {
  testWidgets('Profile setup screen shows the first step fields',
      (WidgetTester tester) async {
    // Note: we only check the screen renders. Tapping "Save profile"
    // would call Firestore, which needs a configured project.
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ProfileSetupScreen()),
      ),
    );

    expect(find.text('Set up your tutor profile'), findsOneWidget);
    expect(find.text('About you'), findsOneWidget);
    expect(find.text('Short bio'), findsOneWidget);
    expect(find.text('Subjects (separate with commas)'), findsOneWidget);
    // The Stepper renders one Continue button per step.
    expect(find.text('Continue'), findsWidgets);
  });
}
