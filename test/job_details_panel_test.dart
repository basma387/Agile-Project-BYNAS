import 'package:bynas/widget/job_details_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('displays numbered requirements and job description', (
      tester,
      ) async {
    const requirements = [
      'Flutter & Dart experience',
      'REST APIs knowledge',
    ];
    const description = 'Build and maintain cross-platform mobile features.';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: JobDetailsPanel(
            requirements: requirements,
            description: description,
          ),
        ),
      ),
    );

    expect(find.text('Requirements:'), findsOneWidget);
    expect(find.text('1. Flutter & Dart experience'), findsOneWidget);
    expect(find.text('2. REST APIs knowledge'), findsOneWidget);

    expect(find.text('Description:'), findsOneWidget);
    expect(find.text(description), findsOneWidget);
  });

  testWidgets('renders empty requirements list cleanly', (tester) async {
    const description = 'General internship role.';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: JobDetailsPanel(
            requirements: [],
            description: description,
          ),
        ),
      ),
    );

    expect(find.text('Requirements:'), findsOneWidget);
    expect(find.text('Description:'), findsOneWidget);
    expect(find.text(description), findsOneWidget);
  });
}