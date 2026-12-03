import 'package:flutter/material.dart';
import '../theme/job_colors.dart';

class NeoButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double width;

  const NeoButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = 166,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: JobColors.button,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: JobColors.border, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black, offset: Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: JobColors.border,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}