import 'package:bynas/screens/signup_student.dart'; // Update path to match your SignUpScreen file
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestApp() {
    return const MaterialApp(
      home: SignUpScreen(),
    );
  }

  Future<void> goToStepTwo(WidgetTester tester) async {
    final nextButton = find.byIcon(Icons.chevron_right);
    await tester.ensureVisible(nextButton);
    await tester.tap(nextButton, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  Future<void> fillStepOne(
      WidgetTester tester, {
        String name = 'Yasmine',
        String job = 'Software Engineering',
        String country = 'Egypt',
        String password = 'password123',
      }) async {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), name);
    await tester.enterText(fields.at(1), job);
    await tester.enterText(fields.at(2), country);
    await tester.enterText(fields.at(3), password);
    await tester.pump();
  }

  group('SignUpScreen (Student) Tests', () {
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

          expect(find.byType(SignUpScreen), findsOneWidget);
          expect(
            find.text(
              'Sign up to find jobs and internships to launch your career.',
            ),
            findsOneWidget,
          );
          expect(find.text('Name'), findsWidgets);
          expect(find.text('Job title/ Major'), findsOneWidget);
          expect(find.text('Country'), findsWidgets);
          expect(find.text('Create Password'), findsOneWidget);
          expect(errors, isEmpty);
          expect(tester.takeException(), isNull);
        });

    testWidgets('2. fills step 1 fields and toggles password visibility',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          await fillStepOne(tester, password: 'mypassword');

          expect(find.text('Yasmine'), findsOneWidget);
          expect(find.text('Software Engineering'), findsOneWidget);
          expect(find.text('Egypt'), findsOneWidget);

          final toggleIcon = find.byIcon(Icons.visibility_off);
          await tester.scrollUntilVisible(
            toggleIcon,
            150,
            scrollable: find.byType(Scrollable).last,
          );

          final passwordField = find.byType(TextField).at(3);
          EditableText editable = tester.widget<EditableText>(
            find
                .descendant(of: passwordField, matching: find.byType(EditableText))
                .first,
          );
          expect(editable.obscureText, isTrue);

          await tester.tap(toggleIcon);
          await tester.pump();

          editable = tester.widget<EditableText>(
            find
                .descendant(of: passwordField, matching: find.byType(EditableText))
                .first,
          );
          expect(editable.obscureText, isFalse);
        });

    testWidgets('3. navigates between step 1 and step 2 using arrow buttons',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          await goToStepTwo(tester);

          expect(find.text('Date of Birth'), findsWidgets);
          expect(find.text('Description (optional)'), findsWidgets);
          expect(find.text('CV (optional)'), findsOneWidget);
          expect(find.text('Google'), findsOneWidget);

          await tester.tap(find.byIcon(Icons.chevron_left), warnIfMissed: false);
          await tester.pumpAndSettle();

          expect(find.text('Name'), findsWidgets);
        });

    testWidgets('4. returns to step 1 and shows error when name is empty',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          await goToStepTwo(tester);

          final signUpButton = find.widgetWithText(ElevatedButton, 'Sign Up');
          await tester.scrollUntilVisible(
            signUpButton,
            150,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(signUpButton);
          await tester.pumpAndSettle();

          expect(find.text('Please enter your Name.'), findsOneWidget);
          expect(find.text('Name'), findsWidgets);
        });

    testWidgets('5. returns to step 1 and shows error when password is under 6 chars',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          await fillStepOne(tester, password: '123');
          await goToStepTwo(tester);

          final signUpButton = find.widgetWithText(ElevatedButton, 'Sign Up');
          await tester.scrollUntilVisible(
            signUpButton,
            150,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(signUpButton);
          await tester.pumpAndSettle();

          expect(
            find.text('Password must be at least 6 characters.'),
            findsOneWidget,
          );
          expect(find.text('Name'), findsWidgets);
        });

    testWidgets('6. shows error on step 2 when date of birth is missing',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          await fillStepOne(tester);
          await goToStepTwo(tester);

          final signUpButton = find.widgetWithText(ElevatedButton, 'Sign Up');
          await tester.scrollUntilVisible(
            signUpButton,
            150,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(signUpButton);
          await tester.pumpAndSettle();

          expect(find.text('Please select your Date of Birth.'), findsOneWidget);
        });

    testWidgets('7. picks date of birth and submits valid student form',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          await fillStepOne(tester);
          await goToStepTwo(tester);

          final dobField = find.text('dd/MM/yyyy');
          await tester.scrollUntilVisible(
            dobField,
            150,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(dobField, warnIfMissed: false);
          await tester.pumpAndSettle();

          expect(find.byType(DatePickerDialog), findsOneWidget);
          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();

          final signUpButton = find.widgetWithText(ElevatedButton, 'Sign Up');
          await tester.scrollUntilVisible(
            signUpButton,
            150,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(signUpButton);
          await tester.pumpAndSettle();

          expect(find.byType(SignUpScreen), findsNothing);
        });
  });
}