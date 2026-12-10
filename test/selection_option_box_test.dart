import 'package:bynas/widget/selection_option_box.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'renders unselected state styling, label, and triggers onTap',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SelectionOptionBox(
              label: 'Student',
              isSelected: false,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Student'), findsOneWidget);

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(SelectionOptionBox),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, Colors.white);

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(SelectionOptionBox),
          matching: find.byType(Container),
        ),
      );
      final decoration = container.decoration as BoxDecoration;
      final border = decoration.border as Border;
      expect(border.top.color, Colors.grey.shade400);
      expect(border.top.width, 1.2);

      await tester.tap(find.text('Student'));
      await tester.pump();
      expect(tapped, isTrue);
    },
  );

  testWidgets('renders selected state styling when isSelected is true', (
      tester,
      ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SelectionOptionBox(
            label: 'Company',
            isSelected: true,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Company'), findsOneWidget);

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(SelectionOptionBox),
        matching: find.byType(Material),
      ),
    );
    expect(material.color, const Color(0xFFFFF8D6));

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(SelectionOptionBox),
        matching: find.byType(Container),
      ),
    );
    final decoration = container.decoration as BoxDecoration;
    final border = decoration.border as Border;
    expect(border.top.color, Colors.black);
    expect(border.top.width, 2);
  });
}