import 'package:bynas/screens/login.dart';
 // Update path to match LoginScreen location
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestWidget() {
    return MaterialApp(
      home: const LoginScreen(),
      routes: {
        '/splash': (context) => const Scaffold(body: Text('Splash Screen')),
      },
    );
  }

  void setDesktopTestViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
  }

  testWidgets('renders login form fields and button', (WidgetTester tester) async {
    setDesktopTestViewport(tester);
    await tester.pumpWidget(createTestWidget());

    expect(find.text('ACCOUNT LOGIN'), findsOneWidget);
    expect(find.text('Log In to Job Board'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('shows validation errors when submitting empty fields', (WidgetTester tester) async {
    setDesktopTestViewport(tester);
    await tester.pumpWidget(createTestWidget());

    await tester.tap(find.text('Log In to Job Board'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('toggles password visibility when eye icon is tapped', (WidgetTester tester) async {
    setDesktopTestViewport(tester);
    await tester.pumpWidget(createTestWidget());

    final passwordField = find.byType(TextFormField).at(1);
    final EditableText editableBefore = tester.widget(find.descendant(
      of: passwordField,
      matching: find.byType(EditableText),
    ));
    expect(editableBefore.obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();

    final EditableText editableAfter = tester.widget(find.descendant(
      of: passwordField,
      matching: find.byType(EditableText),
    ));
    expect(editableAfter.obscureText, isFalse);
  });

  testWidgets('navigates to splash when back button is tapped', (WidgetTester tester) async {
    setDesktopTestViewport(tester);
    await tester.pumpWidget(createTestWidget());

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();

    expect(find.text('Splash Screen'), findsOneWidget);
  });
}