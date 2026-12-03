import 'package:flutter/material.dart';
import '../theme/job_colors.dart';

class JobInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const JobInfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                color: JobColors.border,
                fontWeight: FontWeight.bold,
                fontSize: 17,
                fontFamily: 'monospace',
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                color: JobColors.teal,
                fontStyle: FontStyle.italic,
                fontSize: 17,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}