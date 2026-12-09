import 'package:bynas/widget/text_bar.dart'; // Update path to match your file location
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrapInTestApp(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  group('LabeledField Tests', () {
    testWidgets('renders label, hint, and accepts text input via controller',
            (WidgetTester tester) async {
          final controller = TextEditingController();
          addTearDown(controller.dispose);

          await tester.pumpWidget(
            wrapInTestApp(
              LabeledField(
                label: 'Full Name',
                hint: 'Enter your name',
                controller: controller,
              ),
            ),
          );

          expect(find.text('Full Name'), findsOneWidget);
          expect(find.text('Enter your name'), findsOneWidget);

          await tester.enterText(find.byType(TextField), 'Yasmine');
          await tester.pump();

          expect(controller.text, 'Yasmine');
          expect(find.text('Yasmine'), findsOneWidget);
        });

    testWidgets('toggles password visibility when showVisibilityToggle is true',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            wrapInTestApp(
              const LabeledField(
                label: 'Password',
                hint: 'Enter password',
                obscure: true,
                showVisibilityToggle: true,
              ),
            ),
          );

          expect(find.byIcon(Icons.visibility_off), findsOneWidget);

          EditableText editable = tester.widget<EditableText>(find.byType(EditableText));
          expect(editable.obscureText, isTrue);

          await tester.tap(find.byIcon(Icons.visibility_off));
          await tester.pump();

          expect(find.byIcon(Icons.visibility), findsOneWidget);
          editable = tester.widget<EditableText>(find.byType(EditableText));
          expect(editable.obscureText, isFalse);

          await tester.tap(find.byIcon(Icons.visibility));
          await tester.pump();

          expect(find.byIcon(Icons.visibility_off), findsOneWidget);
          editable = tester.widget<EditableText>(find.byType(EditableText));
          expect(editable.obscureText, isTrue);
        });

    testWidgets('triggers onTap callback when tapped',
            (WidgetTester tester) async {
          var tapped = false;

          await tester.pumpWidget(
            wrapInTestApp(
              LabeledField(
                label: 'Date of Birth',
                hint: 'Select date',
                readOnly: true,
                onTap: () => tapped = true,
              ),
            ),
          );

          await tester.tap(find.byType(TextField));
          await tester.pump();

          expect(tapped, isTrue);
        });
  });

  group('CvUploadField Tests', () {
    testWidgets('renders placeholder and upload icon when no file is selected',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            wrapInTestApp(
              CvUploadField(
                file: null,
                onPicked: (_) {},
              ),
            ),
          );

          expect(find.text('CV (optional)'), findsOneWidget);
          expect(find.text('Upload your CV (PDF / DOC)'), findsOneWidget);
          expect(find.byIcon(Icons.upload_file), findsOneWidget);
          expect(find.byIcon(Icons.close), findsNothing);
        });

    testWidgets('renders selected file name and clears file when close is tapped',
            (WidgetTester tester) async {
          PlatformFile? pickedFile = PlatformFile(
            name: 'cv_resume.pdf',
            size: 1024,
          );

          await tester.pumpWidget(
            StatefulBuilder(
              builder: (context, setState) {
                return wrapInTestApp(
                  CvUploadField(
                    file: pickedFile,
                    onPicked: (newFile) {
                      setState(() => pickedFile = newFile);
                    },
                  ),
                );
              },
            ),
          );

          expect(find.text('cv_resume.pdf'), findsOneWidget);
          expect(find.byIcon(Icons.description), findsOneWidget);
          expect(find.byIcon(Icons.close), findsOneWidget);

          await tester.tap(find.byIcon(Icons.close));
          await tester.pump();

          expect(pickedFile, isNull);
          expect(find.text('Upload your CV (PDF / DOC)'), findsOneWidget);
          expect(find.byIcon(Icons.upload_file), findsOneWidget);
        });
  });
}