import 'package:bynas/screens/job_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

bool richTextContains(Widget widget, String expected) {
  if (widget is RichText) {
    return widget.text.toPlainText().contains(expected);
  }
  return false;
}

void main() {
  Widget createSubject({Size surfaceSize = const Size(412, 915)}) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: surfaceSize),
        child: const JobDetailsScreen(),
      ),
    );
  }

  group('JobDetailsScreen Tests', () {
    testWidgets(
      'renders job details, company info, requirements, and apply button',
          (tester) async {
        await tester.pumpWidget(createSubject());
        await tester.pumpAndSettle();

        expect(find.text('Product Design (UI/UX)\nIntern'), findsOneWidget);
        expect(find.text('SM'), findsOneWidget);
        expect(find.text('Studio Meadow'), findsOneWidget);

        expect(
          find.byWidgetPredicate(
                (w) => richTextContains(w, 'Country: Australia'),
          ),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
                (w) => richTextContains(w, 'Arrangement: Online'),
          ),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
                (w) => richTextContains(w, 'Work Hours: Part-time'),
          ),
          findsOneWidget,
        );

        expect(find.text('UI/UX internship'), findsOneWidget);
        expect(find.text('1. Software engineering graduate'), findsOneWidget);
        expect(find.text('2. Experience using Figma'), findsOneWidget);
        expect(find.text('Apply'), findsOneWidget);
      },
    );

    testWidgets('opens application form bottom sheet when Apply is tapped', (
        tester,
        ) async {
      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      final applyButton = find.text('Apply');
      await tester.ensureVisible(applyButton);
      await tester.tap(applyButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('adapts layout to Row on wide screens (>= 560)', (
        tester,
        ) async {
      await tester.pumpWidget(createSubject(surfaceSize: const Size(900, 800)));
      await tester.pumpAndSettle();

      final meadowOffset = tester.getTopLeft(find.text('Studio Meadow'));
      final internshipOffset = tester.getTopLeft(find.text('UI/UX internship'));

      expect(internshipOffset.dx, greaterThan(meadowOffset.dx));
    });

    testWidgets('adapts layout to Column on narrow screens (< 560)', (
        tester,
        ) async {
      await tester.pumpWidget(createSubject(surfaceSize: const Size(400, 900)));
      await tester.pumpAndSettle();

      final meadowOffset = tester.getTopLeft(find.text('Studio Meadow'));
      final internshipOffset = tester.getTopLeft(find.text('UI/UX internship'));

      expect(internshipOffset.dy, greaterThan(meadowOffset.dy));
    });

    testWidgets('pops route when back button is tapped', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const JobDetailsScreen()),
                  );
                },
                child: const Text('Open Details'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Details'));
      await tester.pumpAndSettle();
      expect(find.text('Studio Meadow'), findsOneWidget);

      await tester.tap(find.byType(IconButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Open Details'), findsOneWidget);
    });
  });
}