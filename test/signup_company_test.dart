import 'package:bynas/screens/signup_company.dart'; // Update path to match your project structure
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestApp({Widget? home}) {
    return MaterialApp(
      home: home ?? const SignupCompanyScreen(),
    );
  }

  group('SignupCompanyScreen Tests', () {
    testWidgets('opens without crashing or throwing Flutter errors',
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

          expect(find.byType(SignupCompanyScreen), findsOneWidget);
          expect(errors, isEmpty);
          expect(tester.takeException(), isNull);
        });

    testWidgets('renders title, subtitle, fields, icons, and Sign Up button',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final titleFinder = find.byWidgetPredicate(
                (widget) =>
            widget is RichText &&
                widget.text.toPlainText().contains('Welcome to'),
          );
          expect(titleFinder, findsOneWidget);

          final fullTitle = tester.widget<RichText>(titleFinder).text.toPlainText();
          expect(fullTitle, contains('Welcome to'));
          expect(fullTitle, contains('GradLaunch'));

          expect(
            find.text('Sign up to create job postings and discover candidates.'),
            findsOneWidget,
          );
          expect(find.text('Company Name'), findsOneWidget);
          expect(find.text('Company Email'), findsOneWidget);
          expect(find.text('Create password'), findsOneWidget);

          expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
          expect(find.byIcon(Icons.school), findsOneWidget);
          expect(find.byIcon(Icons.visibility_off), findsOneWidget);

          expect(find.widgetWithText(ElevatedButton, 'Sign Up'), findsOneWidget);
        });

    testWidgets('toggles password visibility when visibility icon is tapped',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          // Locate the EditableText inside the password field using its hint text
          final passwordFieldFinder = find.widgetWithText(TextFormField, 'Password');
          expect(passwordFieldFinder, findsOneWidget);

          final passwordEditableFinder = find.descendant(
            of: passwordFieldFinder,
            matching: find.byType(EditableText),
          );

          EditableText passwordEditable =
          tester.widget<EditableText>(passwordEditableFinder);
          expect(passwordEditable.obscureText, isTrue);

          await tester.tap(find.byIcon(Icons.visibility_off));
          await tester.pump();

          expect(find.byIcon(Icons.visibility), findsOneWidget);
          passwordEditable = tester.widget<EditableText>(passwordEditableFinder);
          expect(passwordEditable.obscureText, isFalse);

          await tester.tap(find.byIcon(Icons.visibility));
          await tester.pump();

          expect(find.byIcon(Icons.visibility_off), findsOneWidget);
          passwordEditable = tester.widget<EditableText>(passwordEditableFinder);
          expect(passwordEditable.obscureText, isTrue);
        });

    testWidgets('shows validation errors when fields are empty or invalid',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final signUpButton = find.widgetWithText(ElevatedButton, 'Sign Up');
          await tester.ensureVisible(signUpButton);
          await tester.tap(signUpButton);
          await tester.pump();

          expect(find.text('Please enter your company name'), findsOneWidget);
          expect(find.text('Please enter your email'), findsOneWidget);
          expect(find.text('Please create a password'), findsOneWidget);

          // Enter invalid email and short password, and too-short company name
          await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'A');
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Email'),
            'invalid-email',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Password'),
            '123',
          );

          await tester.ensureVisible(signUpButton);
          await tester.tap(signUpButton);
          await tester.pump();

          expect(find.text('Name is too short'), findsOneWidget);
          expect(find.text('Please enter a valid email address'), findsOneWidget);
          expect(
            find.text('Password must be at least 6 characters'),
            findsOneWidget,
          );
        });

    testWidgets('pops back when back button is tapped',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SignupCompanyScreen(),
                        ),
                      );
                    },
                    child: const Text('Open Company Signup'),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Open Company Signup'));
          await tester.pumpAndSettle();
          expect(find.byType(SignupCompanyScreen), findsOneWidget);

          await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
          await tester.pumpAndSettle();

          expect(find.byType(SignupCompanyScreen), findsNothing);
          expect(find.text('Open Company Signup'), findsOneWidget);
        });
  });
}