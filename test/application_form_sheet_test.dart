import 'package:bynas/widget/application_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows required validation errors when submitted empty', (
      tester,
      ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ApplicationFormSheet(),
        ),
      ),
    );

    expect(find.text('Apply for this internship'), findsOneWidget);

    await tester.tap(find.text('Submit'));
    await tester.pump();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Portfolio link is required'), findsOneWidget);
    expect(find.text('Message is required'), findsOneWidget);
  });

  testWidgets('shows invalid email error for bad email format', (
      tester,
      ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ApplicationFormSheet(),
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Yasmine',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'invalid-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Figma / Portfolio link'),
      'https://figma.com/test',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Why are you a good fit?'),
      'Strong Flutter skills',
    );

    await tester.tap(find.text('Submit'));
    await tester.pump();

    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('pops with true when all fields are valid and Submit is tapped', (
      tester,
      ) async {
    dynamic popResult;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                popResult = await showModalBottomSheet<bool>(
                  context: context,
                  builder: (_) => const ApplicationFormSheet(),
                );
              },
              child: const Text('Open Form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Form'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Yasmine',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'yasmine@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Figma / Portfolio link'),
      'https://figma.com/portfolio',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Why are you a good fit?'),
      'Experienced with Flutter and UI design.',
    );

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(popResult, isTrue);
    expect(find.text('Apply for this internship'), findsNothing);
  });
}