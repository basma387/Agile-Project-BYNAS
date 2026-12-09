import 'package:bynas/widget/job_title_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders job title and back button and triggers onBack', (
      tester,
      ) async {
    var backTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JobTitleHeader(
            title: 'Flutter Developer Intern',
            onBack: () => backTapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Flutter Developer Intern'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pump();

    expect(backTapped, isTrue);
  });
}