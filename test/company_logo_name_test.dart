import 'package:bynas/widget/company_logo_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders company initials and company name', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CompanyLogoName(
            initials: 'SM',
            name: 'Studio Meadow',
          ),
        ),
      ),
    );

    expect(find.text('SM'), findsOneWidget);
    expect(find.text('Studio Meadow'), findsOneWidget);
  });
}