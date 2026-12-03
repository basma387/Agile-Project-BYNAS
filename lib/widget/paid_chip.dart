import 'package:flutter/material.dart';
import '../theme/job_colors.dart';

class PaidChip extends StatelessWidget {
  final String label;
  const PaidChip({super.key, this.label = 'Paid'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 2),
      decoration: BoxDecoration(
        color: JobColors.chipFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JobColors.chipBorder, width: 2),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: JobColors.chipText,
          fontFamily: 'monospace',
          fontSize: 15,
        ),
      ),
    );
  }
}