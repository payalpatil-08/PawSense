// This is a basic Flutter widget test for PawSense.

import 'package:flutter_test/flutter_test.dart';
import 'package:paw_sense/main.dart';

void main() {
  testWidgets('PawSense app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PawSenseApp());

    // Verify that PawSenseApp builds successfully
    expect(find.byType(PawSenseApp), findsOneWidget);
  });
}