import 'package:bynas/widget/job_info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders label and value inside RichText', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: JobInfoRow(
            label: 'Location',
            value: 'Nasr City, Cairo',
          ),
        ),
      ),
    );

    final richTextFinder = find.byType(RichText);
    expect(richTextFinder, findsOneWidget);

    final richText = tester.widget<RichText>(richTextFinder);
    expect(richText.text.toPlainText(), 'Location: Nasr City, Cairo');
  });
}