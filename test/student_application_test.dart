import 'package:bynas/screens/student_application_submission.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('displays CV links placeholder text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StudentApplication(),
      ),
    );

    expect(
      find.text('This Is the screen where students paster their CV links'),
      findsOneWidget,
    );
  });
}