import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:face_insight_ai/main.dart';

void main() {
  testWidgets('Home page shows app name and upload button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FaceInsightApp());

    expect(find.text('Face Insight AI'), findsOneWidget);
    expect(find.text('Upload Photo'), findsOneWidget);
  });
}
