import 'package:bynas/widget/sign_up_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SignUpButton renders label and triggers onTap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SignUpButton(onTap: () => tapped = true),
        ),
      ),
    );

    expect(find.text('Sign Up'), findsOneWidget);

    await tester.tap(find.text('Sign Up'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('GoogleButton renders G and Google labels and triggers onTap', (
      tester,
      ) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GoogleButton(onTap: () => tapped = true),
        ),
      ),
    );

    expect(find.text('G'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);

    await tester.tap(find.text('Google'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('OrDivider renders divider text and two dividers', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OrDivider(),
        ),
      ),
    );

    expect(find.text('Or sign up with'), findsOneWidget);
    expect(find.byType(Divider), findsNWidgets(2));
  });

  testWidgets(
    'SignUpSection renders all sub-widgets and forwards both callbacks',
        (tester) async {
      var googleTapped = false;
      var signUpTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SignUpSection(
              onGoogle: () => googleTapped = true,
              onSignUp: () => signUpTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Or sign up with'), findsOneWidget);
      expect(find.text('Google'), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);

      await tester.tap(find.text('Google'));
      await tester.pump();
      expect(googleTapped, isTrue);

      await tester.tap(find.text('Sign Up'));
      await tester.pump();
      expect(signUpTapped, isTrue);
    },
  );
}