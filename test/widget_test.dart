import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('gin525 secure chat'))),
    );
    expect(find.text('gin525 secure chat'), findsOneWidget);
  });
}
