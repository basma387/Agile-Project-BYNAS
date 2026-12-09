import 'package:bynas/screens/signup_company.dart';
import 'package:bynas/screens/signup_main.dart'; // Update path to match your project structure
import 'package:bynas/screens/signup_student.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestApp() {
    return MaterialApp(
      home: const SignupMainScreen(),
      routes: {
        '/splash': (context) => const Scaffold(
          body: Center(child: Text('Splash Screen')),
        ),
      },
    );
  }

  group('SignupMainScreen Tests', () {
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

          expect(find.byType(SignupMainScreen), findsOneWidget);
          expect(errors, isEmpty);
          expect(tester.takeException(), isNull);
        });

    testWidgets('renders title, prompt, icons, and role buttons',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          // Match only the RichText widget that contains the welcome title
          final titleFinder = find.byWidgetPredicate(
                (widget) =>
            widget is RichText &&
                widget.text.toPlainText().contains('Welcome to'),
          );
          expect(titleFinder, findsOneWidget);

          final richText = tester.widget<RichText>(titleFinder);
          final fullTitle = richText.text.toPlainText();
          expect(fullTitle, contains('Welcome to'));
          expect(fullTitle, contains('GradLaunch'));

          expect(find.text('Sign Up as:'), findsOneWidget);
          expect(find.byIcon(Icons.school), findsOneWidget);
          expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);

          expect(find.widgetWithText(ElevatedButton, 'Student'), findsOneWidget);
          expect(find.widgetWithText(ElevatedButton, 'Company'), findsOneWidget);
        });

    testWidgets('navigates to SignUpScreen when Student button is tapped',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final studentButton = find.widgetWithText(ElevatedButton, 'Student');
          await tester.ensureVisible(studentButton);
          await tester.tap(studentButton);
          await tester.pumpAndSettle();

          expect(find.byType(SignUpScreen), findsOneWidget);
        });

    testWidgets('navigates to SignupCompanyScreen when Company button is tapped',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final companyButton = find.widgetWithText(ElevatedButton, 'Company');
          await tester.ensureVisible(companyButton);
          await tester.tap(companyButton);
          await tester.pumpAndSettle();

          expect(find.byType(SignupCompanyScreen), findsOneWidget);
        });

    testWidgets('navigates to /splash when back button is tapped',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
          await tester.pumpAndSettle();

          expect(find.text('Splash Screen'), findsOneWidget);
        });
  });
}