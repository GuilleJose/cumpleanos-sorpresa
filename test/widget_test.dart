// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cumpleanos_sorpresa/main.dart';

void main() {
  testWidgets('shows the birthday surprise welcome page', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BirthdayApp());
    await tester.pumpAndSettle();

    expect(find.text('Querida mía...'), findsOneWidget);
    expect(find.text('Abrir mi sorpresa'), findsOneWidget);
  });
}
