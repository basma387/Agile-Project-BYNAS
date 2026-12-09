import 'package:bynas/widget/job_board_widgets.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JobBoardHeader Tests', () {
    testWidgets('renders title, badge, and triggers callbacks', (tester) async {
      var backTapped = false;
      var profileTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobBoardHeader(
              onBackTap: () => backTapped = true,
              onProfileTap: () => profileTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Job Postings'), findsOneWidget);
      expect(find.text('SM'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
      expect(find.byIcon(Icons.school), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pump();
      expect(backTapped, isTrue);

      await tester.tap(find.text('SM'));
      await tester.pump();
      expect(profileTapped, isTrue);
    });
  });

  group('AddJobButton Tests', () {
    testWidgets('renders add icon and triggers onTap', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AddJobButton(onTap: () => tapped = true),
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  group('JobPostingCard Tests', () {
    testWidgets('displays title, applicants count, and triggers onDetailsTap', (
        tester,
        ) async {
      var detailsTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 220,
              child: JobPostingCard(
                title: 'Flutter Intern',
                applicantsCount: 5,
                onDetailsTap: () => detailsTapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Flutter Intern'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
              (widget) =>
          widget is RichText &&
              widget.text.toPlainText().contains('5 New Applicants'),
        ),
        findsOneWidget,
      );
      expect(find.text('Details'), findsOneWidget);

      await tester.tap(find.text('Details'));
      await tester.pump();
      expect(detailsTapped, isTrue);
    });
  });
}