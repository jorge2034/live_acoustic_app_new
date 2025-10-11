// Test básico para la aplicación Studio94 Radio

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio94/main.dart';

void main() {
  testWidgets('Studio94 app loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const Studio94App());

    // Verify that the app loads
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
