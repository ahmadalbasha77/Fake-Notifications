import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:face_insight_ai/main.dart';

void main() {
  testWidgets('Splash screen shows app name then navigates to home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AnimalMatchApp());
    await tester.pump();

    expect(find.text('Animal Match AI'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Upload Photo'), findsOneWidget);
  });
}
