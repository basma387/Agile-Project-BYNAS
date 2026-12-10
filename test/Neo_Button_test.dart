import 'package:bynas/widget/neo_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders button text, uses default width, and triggers onPressed', (
      tester,
      ) async {
    var pressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NeoButton(
              text: 'Apply Now',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Apply Now'), findsOneWidget);
    expect(tester.getSize(find.byType(NeoButton)).width, 166);

    await tester.tap(find.text('Apply Now'));
    await tester.pump();

    expect(pressed, isTrue);
  });

  testWidgets('applies custom width when provided', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NeoButton(
              text: 'Submit',
              width: 220,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(NeoButton)).width, 220);
  });
}