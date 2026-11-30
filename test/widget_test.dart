// Basic smoke test for the Sporto app.
//
// Verifies that the app boots into the splash screen without throwing,
// since the app has no counter or backend logic to test yet.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:sporto/main.dart';
import 'package:sporto/screens/splash/splash_screen.dart';

void main() {
  testWidgets('App boots and shows the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SportoApp());

    expect(find.byType(SplashScreen), findsOneWidget);

    // Dispose the splash before its asynchronous navigation begins.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
