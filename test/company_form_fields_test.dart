import 'package:bynas/widget/company_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'renders labels, updates controllers on text entry, and toggles password visibility',
        (tester) async {
      final nameCtrl = TextEditingController();
      final emailCtrl = TextEditingController();
      final passCtrl = TextEditingController();
      var obscure = true;
      var toggleCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: CompanyFormFields(
                  companyNameController: nameCtrl,
                  emailController: emailCtrl,
                  passwordController: passCtrl,
                  obscurePassword: obscure,
                  onTogglePassword: () {
                    toggleCount++;
                    setState(() => obscure = !obscure);
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Company Name'), findsOneWidget);
      expect(find.text('Company Email'), findsOneWidget);
      expect(find.text('Create password'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Bynas Corp',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'hr@bynas.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'Secret123',
      );

      expect(nameCtrl.text, 'Bynas Corp');
      expect(emailCtrl.text, 'hr@bynas.com');
      expect(passCtrl.text, 'Secret123');

      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      expect(toggleCount, 1);
      expect(find.byIcon(Icons.visibility), findsOneWidget);

      nameCtrl.dispose();
      emailCtrl.dispose();
      passCtrl.dispose();
    },
  );
}