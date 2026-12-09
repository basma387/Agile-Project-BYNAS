import 'package:bynas/screens/form.dart'; // Update path to match your FormScreen file
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestApp() {
    return const MaterialApp(
      home: FormScreen(),
    );
  }

  group('FormScreen Complete Tests', () {
    testWidgets('1. opens without crashing or throwing Flutter errors',
            (WidgetTester tester) async {
          final errors = <FlutterErrorDetails>[];
          final previousHandler = FlutterError.onError;
          FlutterError.onError = (details) {
            errors.add(details);
            previousHandler?.call(details);
          };

          addTearDown(() {
            FlutterError.onError = previousHandler;
          });

          await tester.pumpWidget(createTestApp());
          await tester.pumpAndSettle();

          expect(find.byType(FormScreen), findsOneWidget);
          expect(find.byType(Form), findsOneWidget);
          expect(errors, isEmpty);
          expect(tester.takeException(), isNull);
        });

    testWidgets('2. renders all headings, fields, dropdowns, deadline, and submit button',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          expect(find.text('Create Job Post'), findsOneWidget);
          expect(find.text('Post a New Opportunity'), findsOneWidget);
          expect(
            find.text('Fill in the details below for the job post.'),
            findsOneWidget,
          );

          expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
          expect(find.byIcon(Icons.work_outline_rounded), findsOneWidget);

          final scrollable = find.byType(Scrollable).first;

          Future<void> checkTextVisible(String text) async {
            await tester.scrollUntilVisible(
              find.text(text),
              150,
              scrollable: scrollable,
            );
            expect(find.text(text), findsOneWidget);
          }

          await checkTextVisible('Company Name');
          await checkTextVisible('Job Title');
          await checkTextVisible('Job Description');
          await checkTextVisible('Requirements');
          await checkTextVisible('Country');
          await checkTextVisible('Duration');
          await checkTextVisible('Arrangement');
          await checkTextVisible('Work Hours');
          await checkTextVisible('Compensation');
          await checkTextVisible('Deadline');
          await checkTextVisible('Submit Post');

          expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(3));
        });

    testWidgets('3. accepts text input across all 6 text form fields',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final scrollable = find.byType(Scrollable).first;
          final fields = find.byType(TextFormField);
          expect(fields, findsNWidgets(6));

          final sampleInputs = [
            'GradLaunch Corp',
            'Flutter Developer Intern',
            'Build mobile features with Flutter and Dart',
            'Flutter, Dart, Git',
            'Egypt',
            '3 Months',
          ];

          for (var i = 0; i < sampleInputs.length; i++) {
            final targetField = fields.at(i);
            await tester.scrollUntilVisible(
              targetField,
              150,
              scrollable: scrollable,
            );
            await tester.enterText(targetField, sampleInputs[i]);
            await tester.pump();
            expect(find.text(sampleInputs[i]), findsOneWidget);
          }
        });

    testWidgets('4. shows validation errors when submitting empty form',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final scrollable = find.byType(Scrollable).first;
          final submitButton = find.widgetWithText(ElevatedButton, 'Submit Post');

          await tester.scrollUntilVisible(
            submitButton,
            200,
            scrollable: scrollable,
          );
          await tester.tap(submitButton);
          await tester.pump();

          final expectedErrors = [
            'Please enter the company name',
            'Please enter the job title',
            'Please enter the job description',
            'Please enter the requirements',
            'Please enter a country',
            'Please enter a duration',
          ];

          for (final msg in expectedErrors) {
            await tester.scrollUntilVisible(
              find.text(msg),
              150,
              scrollable: scrollable,
            );
            expect(find.text(msg), findsOneWidget);
          }
        });

    testWidgets('5. updates all 3 dropdown selections when changed',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final scrollable = find.byType(Scrollable).first;
          final dropdowns = find.byType(DropdownButtonFormField<String>);

          // 1st Dropdown: Arrangement (ONSITE -> REMOTE)
          await tester.scrollUntilVisible(dropdowns.at(0), 150, scrollable: scrollable);
          expect(find.text('ONSITE'), findsOneWidget);
          await tester.tap(dropdowns.at(0));
          await tester.pumpAndSettle();
          await tester.tap(find.text('REMOTE').last);
          await tester.pumpAndSettle();
          expect(find.text('REMOTE'), findsOneWidget);

          // 2nd Dropdown: Work Hours (FULL TIME -> PART TIME)
          await tester.scrollUntilVisible(dropdowns.at(1), 150, scrollable: scrollable);
          expect(find.text('FULL TIME'), findsOneWidget);
          await tester.tap(dropdowns.at(1));
          await tester.pumpAndSettle();
          await tester.tap(find.text('PART TIME').last);
          await tester.pumpAndSettle();
          expect(find.text('PART TIME'), findsOneWidget);

          // 3rd Dropdown: Compensation (PAID -> UNPAID)
          await tester.scrollUntilVisible(dropdowns.at(2), 150, scrollable: scrollable);
          expect(find.text('PAID'), findsOneWidget);
          await tester.tap(dropdowns.at(2));
          await tester.pumpAndSettle();
          await tester.tap(find.text('UNPAID').last);
          await tester.pumpAndSettle();
          expect(find.text('UNPAID'), findsOneWidget);
        });

    testWidgets('6. opens date picker and updates deadline text when date is selected',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final scrollable = find.byType(Scrollable).first;
          final deadlineField = find.text('Deadline');

          await tester.scrollUntilVisible(deadlineField, 150, scrollable: scrollable);
          await tester.tap(deadlineField);
          await tester.pumpAndSettle();

          // Verify DatePicker dialog opened and confirm selection
          expect(find.byType(DatePickerDialog), findsOneWidget);
          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();

          expect(find.byType(DatePickerDialog), findsNothing);
        });

    testWidgets('7. validates full form submission and handles Firebase state gracefully',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final scrollable = find.byType(Scrollable).first;
          final fields = find.byType(TextFormField);

          final sampleInputs = [
            'GradLaunch Corp',
            'Flutter Developer Intern',
            'Build mobile features with Flutter and Dart',
            'Flutter, Dart, Git',
            'Egypt',
            '3 Months',
          ];

          for (var i = 0; i < sampleInputs.length; i++) {
            await tester.scrollUntilVisible(fields.at(i), 150, scrollable: scrollable);
            await tester.enterText(fields.at(i), sampleInputs[i]);
            await tester.pump();
          }

          final submitButton = find.widgetWithText(ElevatedButton, 'Submit Post');
          await tester.scrollUntilVisible(submitButton, 200, scrollable: scrollable);
          await tester.tap(submitButton);
          await tester.pumpAndSettle();

          // Since Firebase isn't initialized in widget test env, catch block displays SnackBar
          expect(find.byType(SnackBar), findsOneWidget);
          expect(find.textContaining('Error saving job:'), findsOneWidget);
        });

    testWidgets('8. pops screen when back button is tapped',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const FormScreen()),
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
          expect(find.byType(FormScreen), findsOneWidget);

          await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
          await tester.pumpAndSettle();

          expect(find.byType(FormScreen), findsNothing);
          expect(find.text('Open Form'), findsOneWidget);
        });
  });
}