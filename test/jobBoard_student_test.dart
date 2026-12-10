import 'package:bynas/screens/jobBoard_student.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('renders initial opportunities and filters by Saved and Applied', (
      tester,
      ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: JobBoardStudent(),
      ),
    );

    expect(find.text('Opportunities'), findsOneWidget);
    expect(find.text('Canopy Labs'), findsOneWidget);
    expect(find.text('Studio Meadow'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('Canopy Labs'), findsOneWidget);
    expect(find.text('Studio Meadow'), findsNothing);

    await tester.tap(find.text('Applied'));
    await tester.pumpAndSettle();

    expect(find.text('No opportunities here yet'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Canopy Labs'), findsOneWidget);
    expect(find.text('Studio Meadow'), findsOneWidget);
  });

  testWidgets('toggles bookmark saved state from card', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: JobBoardStudent(),
      ),
    );

    final borderBookmarks = find.byIcon(Icons.bookmark_border_rounded);
    expect(borderBookmarks, findsOneWidget);

    await tester.tap(borderBookmarks);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('Canopy Labs'), findsOneWidget);
    expect(find.text('Studio Meadow'), findsOneWidget);
  });

  testWidgets('opens details screen when Details is tapped', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: JobBoardStudent(),
      ),
    );

    await tester.tap(find.text('Details').first);
    await tester.pumpAndSettle();

    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Not applied yet'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
  });

  testWidgets('calls custom onBack callback when back icon is tapped', (
      tester,
      ) async {
    var backed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: JobBoardStudent(
          onBack: () => backed = true,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pump();

    expect(backed, isTrue);
  });
}