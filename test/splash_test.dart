import 'package:bynas/screens/splash.dart'; // Update path to match your actual splash file
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestApp() {
    return MaterialApp(
      home: const SplashScreen(),
      routes: {
        '/signup': (context) => const Scaffold(
          body: Center(child: Text('Sign Up Screen')),
        ),
        '/login': (context) => const Scaffold(
          body: Center(child: Text('Login Screen')),
        ),
      },
    );
  }

  group('SplashScreen Tests', () {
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

          expect(find.byType(SplashScreen), findsOneWidget);
          expect(find.byType(CustomPaint), findsWidgets);
          expect(errors, isEmpty);
          expect(tester.takeException(), isNull);
        });

    testWidgets('renders badge, headings, stats card, icons, and action buttons',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          expect(find.text('CAMPUS CAREER LAUNCHPAD'), findsOneWidget);
          expect(find.text("GRADLAUNCH • CLASS OF '26 & '27"), findsOneWidget);
          expect(find.text('Real internships.'), findsOneWidget);
          expect(find.text('Zero fluff.'), findsOneWidget);
          expect(
            find.text(
              'Verified paid roles, direct recruiter drops, and fair stipends built exclusively for students.',
            ),
            findsOneWidget,
          );

          expect(find.text('100%'), findsOneWidget);
          expect(find.text('Paid Roles'), findsOneWidget);
          expect(find.text('48 hrs'), findsOneWidget);
          expect(find.text('Avg. Reply'), findsOneWidget);
          expect(find.text('Verified'), findsOneWidget);
          expect(find.text('Admin Checked'), findsOneWidget);

          expect(find.byIcon(Icons.star), findsOneWidget);
          expect(find.byIcon(Icons.school), findsOneWidget);
          expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
          expect(find.byIcon(Icons.login), findsOneWidget);

          expect(find.text('Sign Up'), findsOneWidget);
          expect(find.text('Login to Job Board'), findsOneWidget);
        });

    testWidgets('navigates to /signup when Sign Up button is tapped',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final signUpButton = find.text('Sign Up');
          await tester.ensureVisible(signUpButton);
          await tester.tap(signUpButton);
          await tester.pumpAndSettle();

          expect(find.text('Sign Up Screen'), findsOneWidget);
        });

    testWidgets('navigates to /login when Login to Job Board button is tapped',
            (WidgetTester tester) async {
          await tester.pumpWidget(createTestApp());

          final loginButton = find.text('Login to Job Board');
          await tester.ensureVisible(loginButton);
          await tester.tap(loginButton);
          await tester.pumpAndSettle();

          expect(find.text('Login Screen'), findsOneWidget);
        });
  });
}