import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_app_fyp/features/auth/login_screen.dart';

void main() {
  testWidgets('Login screen shows email, password fields and login button',
      (WidgetTester tester) async {
    // Note: we only check the screen renders. Tapping "Log in" would call
    // Firebase, which needs a configured project (Milestone 2, user step).
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
    expect(find.text("Don't have an account? Sign up"), findsOneWidget);
  });
}
