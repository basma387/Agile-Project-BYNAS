import 'package:bynas/widget/paid_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders default Paid label when no label is provided', (
      tester,
      ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PaidChip(),
        ),
      ),
    );

    expect(find.text('Paid'), findsOneWidget);
  });

  testWidgets('renders custom label when provided', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PaidChip(label: 'Unpaid'),
        ),
      ),
    );

    expect(find.text('Unpaid'), findsOneWidget);
  });
}