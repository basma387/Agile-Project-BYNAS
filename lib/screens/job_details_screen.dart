import 'package:flutter/material.dart';
import '../theme/job_colors.dart';
import '../widget/application_form_sheet.dart';
import '../widget/company_logo_name.dart';
import '../widget/job_details_panel.dart';
import '../widget/job_info_row.dart';
import '../widget/job_title_header.dart';
import '../widget/neo_button.dart';
import '../widget/paid_chip.dart';

class JobDetailsScreen extends StatelessWidget {
  const JobDetailsScreen({super.key});

  Future<void> _onApply(BuildContext context) async {
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: JobColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const ApplicationFormSheet(),
    );

    if (submitted == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application submitted successfully ✅')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final infoColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CompanyLogoName(initials: 'SM', name: 'Studio Meadow'),
        const SizedBox(height: 18),
        const PaidChip(),
        const SizedBox(height: 6),
        const JobInfoRow(label: 'Country', value: 'Australia'),
        const JobInfoRow(label: 'Arrangement', value: 'Online'),
        const JobInfoRow(label: 'Work Hours', value: 'Part-time'),
        const SizedBox(height: 14),
        NeoButton(text: 'Apply', onPressed: () => _onApply(context)),
      ],
    );

    const panel = JobDetailsPanel(
      requirements: [
        'Software engineering graduate',
        'Experience using Figma',
      ],
      description: 'UI/UX internship',
    );

    return Scaffold(
      backgroundColor: JobColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              JobTitleHeader(
                title: 'Product Design (UI/UX)\nIntern',
                onBack: () => Navigator.maybePop(context),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.black, width: 1.5),
                  boxShadow: const [
                    BoxShadow(color: Colors.black, offset: Offset(0, 6)),
                  ],
                ),
                child: LayoutBuilder(
                  builder: (context, c) {
                    // شاشة عريضة (ديسكتوب/تابلت) = زي الصورة بالظبط
                    if (c.maxWidth >= 560) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: infoColumn),
                          const SizedBox(width: 20),
                          const Expanded(child: panel),
                        ],
                      );
                    }
                    // موبايل ضيق = تحت بعض
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [infoColumn, const SizedBox(height: 16), panel],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}