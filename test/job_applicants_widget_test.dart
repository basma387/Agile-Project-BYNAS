import 'package:bynas/widget/job_applicants_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApplicantItem Unit Tests', () {
    test('initializes with ApplicantStatus.none by default', () {
      final applicant = ApplicantItem(
        id: '1',
        name: 'Yasmine',
        cvUrl: 'https://example.com/cv.pdf',
        timeAgo: '2h ago',
      );

      expect(applicant.id, '1');
      expect(applicant.name, 'Yasmine');
      expect(applicant.cvUrl, 'https://example.com/cv.pdf');
      expect(applicant.timeAgo, '2h ago');
      expect(applicant.status, ApplicantStatus.none);
    });
  });

  group('Job Applicants Widgets Tests', () {
    testWidgets('JobApplicantsHeader triggers onBackTap and onProfileTap', (
        tester,
        ) async {
      var backTapped = false;
      var profileTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobApplicantsHeader(
              onBackTap: () => backTapped = true,
              onProfileTap: () => profileTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Job Postings'), findsOneWidget);
      expect(find.text('SM'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pump();
      expect(backTapped, isTrue);

      await tester.tap(find.text('SM'));
      await tester.pump();
      expect(profileTapped, isTrue);
    });

    testWidgets('ApplicantActionPill renders label, icon, and fires onTap', (
        tester,
        ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApplicantActionPill(
              label: 'Accept',
              icon: Icons.check,
              borderColor: JobApplicantsPalette.tealText,
              textColor: JobApplicantsPalette.tealText,
              isSelected: false,
              activeFillColor: JobApplicantsPalette.tealText,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Accept'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(find.text('Accept'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets(
      'ApplicantTileCard shows applicant details and triggers CV & status callbacks',
          (tester) async {
        var cvTapped = false;
        ApplicantStatus? selectedStatus;

        final applicant = ApplicantItem(
          id: 'app-1',
          name: 'Omar Hassan',
          cvUrl: 'https://drive.google.com/omar-cv',
          timeAgo: '15m ago',
          status: ApplicantStatus.none,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ApplicantTileCard(
                applicant: applicant,
                onCvTap: () => cvTapped = true,
                onStatusSelected: (status) => selectedStatus = status,
              ),
            ),
          ),
        );

        expect(find.text('Omar Hassan'), findsOneWidget);
        expect(find.text('https://drive.google.com/omar-cv'), findsOneWidget);
        expect(find.text('15m ago'), findsOneWidget);

        await tester.tap(find.text('https://drive.google.com/omar-cv'));
        await tester.pump();
        expect(cvTapped, isTrue);

        await tester.tap(find.text('Shortlist'));
        await tester.pump();
        expect(selectedStatus, ApplicantStatus.shortlisted);
      },
    );

    testWidgets(
      'JobApplicantsContainerCard displays job title, count, and forwards actions',
          (tester) async {
        String? tappedCvUrl;
        ApplicantItem? statusApplicant;
        ApplicantStatus? statusValue;

        final applicants = [
          ApplicantItem(
            id: '101',
            name: 'Nourhan Ali',
            cvUrl: 'https://example.com/nourhan.pdf',
            timeAgo: '1h ago',
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: JobApplicantsContainerCard(
                  jobTitle: 'Flutter Developer Intern',
                  newApplicantsCount: 3,
                  applicants: applicants,
                  onCvTap: (url) => tappedCvUrl = url,
                  onStatusAction: (applicant, status) {
                    statusApplicant = applicant;
                    statusValue = status;
                  },
                ),
              ),
            ),
          ),
        );

        expect(find.text('Flutter Developer Intern'), findsOneWidget);
        expect(find.text('Nourhan Ali'), findsOneWidget);
        expect(find.textContaining('3'), findsOneWidget);
        expect(find.textContaining('New Applicants'), findsOneWidget);

        await tester.tap(find.text('https://example.com/nourhan.pdf'));
        await tester.pump();
        expect(tappedCvUrl, 'https://example.com/nourhan.pdf');

        await tester.tap(find.text('Accept'));
        await tester.pump();
        expect(statusApplicant?.id, '101');
        expect(statusValue, ApplicantStatus.accepted);
      },
    );
  });
}