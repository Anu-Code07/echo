import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:echo/core/widgets/echo_brand_name.dart';

void main() {
  testWidgets('Echo brand name renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EchoBrandName())),
    );
    expect(find.text('Echo'), findsOneWidget);
  });
}
