import 'package:bynas/widget/student_board_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  // ------------------------------------------------------------
  // Unit Tests (StudentOpportunity Model & OpportunityStatus)
  // ------------------------------------------------------------
  group('StudentOpportunity Unit Tests', () {
    test('initializes with default saved=false and status=none', () {
      final opportunity = StudentOpportunity(
        company: 'Canopy Labs',
        initials: 'CL',
        title: 'Flutter Intern',
        pay: '\$30/hr',
        details: 'Remote',
      );

      expect(opportunity.saved, isFalse);
      expect(opportunity.status, OpportunityStatus.none);
    });

    test('updates saved flag and opportunity status properly', () {
      final opportunity = StudentOpportunity(
        company: 'Studio Meadow',
        initials: 'SM',
        title: 'UI/UX Intern',
        pay: 'Paid',
        details: 'Hybrid',
      );

      opportunity.saved = true;
      opportunity.status = OpportunityStatus.shortlisted;

      expect(opportunity.saved, isTrue);
      expect(opportunity.status, OpportunityStatus.shortlisted);
    });
  });

  // ------------------------------------------------------------
  // Widget Tests (Header, FilterBar, FilterChip, Pill, Card)
  // ------------------------------------------------------------
  group('Student Board Widgets Tests', () {
    testWidgets('StudentBoardHeader renders icons and triggers onBack', (
        tester,
        ) async {
      var backPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentBoardHeader(
              onBack: () => backPressed = true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
      expect(find.byIcon(Icons.school_rounded), findsOneWidget);
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pump();

      expect(backPressed, isTrue);
    });

    testWidgets('StudentFilterBar renders chips and notifies selected index', (
        tester,
        ) async {
      int? tappedIndex;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentFilterBar(
              labels: const ['All', 'Saved', 'Applied'],
              selected: 0,
              onSelected: (index) => tappedIndex = index,
            ),
          ),
        ),
      );

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Applied'), findsOneWidget);

      await tester.tap(find.text('Applied'));
      await tester.pump();

      expect(tappedIndex, 2);
    });

    testWidgets('StudentPill renders provided text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentPill(
              text: 'Remote.12 Weeks',
              background: StudentPalette.modeBg,
              border: StudentPalette.modeBorder,
              fontSize: 15,
            ),
          ),
        ),
      );

      expect(find.text('Remote.12 Weeks'), findsOneWidget);
    });

    testWidgets(
      'StudentOpportunityCard displays fields and fires bookmark & details actions',
          (tester) async {
        var bookmarkToggled = false;
        var detailsOpened = false;

        final opportunity = StudentOpportunity(
          company: 'Canopy Labs',
          initials: 'CL',
          title: 'Flutter Intern',
          pay: '\$38/hr',
          details: 'Remote.12 Weeks',
          saved: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 433,
                height: 220,
                child: StudentOpportunityCard(
                  opportunity: opportunity,
                  onToggleSaved: () => bookmarkToggled = true,
                  onDetails: () => detailsOpened = true,
                ),
              ),
            ),
          ),
        );

        expect(find.text('CL'), findsOneWidget);
        expect(find.text('Canopy Labs'), findsOneWidget);
        expect(find.text('Flutter Intern'), findsOneWidget);
        expect(find.text('\$38/hr'), findsOneWidget);
        expect(find.text('Remote.12 Weeks'), findsOneWidget);
        expect(find.text('Details'), findsOneWidget);
        expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);

        await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
        await tester.pump();
        expect(bookmarkToggled, isTrue);

        await tester.tap(find.text('Details'));
        await tester.pump();
        expect(detailsOpened, isTrue);
      },
    );
  });
}