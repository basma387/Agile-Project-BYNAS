import 'package:flutter/material.dart';
import '../theme/job_colors.dart';

class JobTitleHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const JobTitleHeader({super.key, required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: JobColors.border, size: 22),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 48),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          decoration: BoxDecoration(
            color: JobColors.background,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: JobColors.border, width: 2),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              fontSize: 17,
              height: 1.3,
              color: JobColors.border,
            ),
          ),
        ),
      ],
    );
  }
}