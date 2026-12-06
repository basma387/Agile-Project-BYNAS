import 'package:flutter/material.dart';
import '../theme/job_colors.dart';

class CompanyLogoName extends StatelessWidget {
  final String initials;
  final String name;

  const CompanyLogoName({super.key, required this.initials, required this.name});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: JobColors.dark,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            initials,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Text(
            name,
            style: const TextStyle(
              color: JobColors.teal,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }
}