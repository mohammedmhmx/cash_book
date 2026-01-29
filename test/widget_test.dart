import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cash_book/main.dart';

void main() {
  testWidgets('CashBook app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CashBookApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}