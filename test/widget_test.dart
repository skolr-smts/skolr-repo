// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:skolr/main.dart';

void main() {
  testWidgets('Login screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SkolrApp());

    // Verify that the login screen is displayed.
    expect(find.text('STUDENT LOGIN'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    // Scroll to the login button to ensure it is visible.
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pump();

    // Enter text into the email and password fields.
    await tester.enterText(find.byType(TextField).at(0), 'test@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');

    // Tap the login button.
    await tester.tap(find.text('Login'));
    await tester.pump();

    // Verify that the loading indicator is displayed.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for the loading to complete.
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verify that the loading indicator is no longer displayed.
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
