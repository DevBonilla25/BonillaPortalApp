// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can use WidgetTester to find child widgets in the widget
// tree, read the values of widget properties, and verify they match expectations.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bonilla_portal/main.dart';

void main() {
  testWidgets('MyApp arranca sin excepción', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(pushNotificationsProvider: pushNotificationsProvider));
    await tester.pump();
    expect(find.byType(MyApp), findsOneWidget);
  });
}
