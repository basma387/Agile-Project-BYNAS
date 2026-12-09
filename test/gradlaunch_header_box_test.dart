import 'package:bynas/widget/gradlaunch_header_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders title, subtitle, and back button and triggers onBack', (
      tester,
      ) async {
    var backPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GradLaunchHeaderBox(
            subtitle: 'Create your student or company account',
            onBack: () => backPressed = true,
          ),
        ),
      ),
    );

    expect(find.text('Welcome to GradLaunch'), findsOneWidget);
    expect(
      find.text('Create your student or company account'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pump();

    expect(backPressed, isTrue);
  });

  testWidgets('uses default maybePop when onBack is null', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(
                      body: GradLaunchHeaderBox(
                        subtitle: 'Step 1',
                      ),
                    ),
                  ),
                );
              },
              child: const Text('Open Header'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Header'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to GradLaunch'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to GradLaunch'), findsNothing);
  });
}