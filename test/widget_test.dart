import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:church_attendance_app/main.dart';

void main() {
  testWidgets('Test app startup', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}