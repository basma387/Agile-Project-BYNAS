import 'package:flutter/material.dart';
import '../theme/job_colors.dart';

class JobDetailsPanel extends StatelessWidget {
  final List<String> requirements;
  final String description;

  const JobDetailsPanel({
    super.key,
    required this.requirements,
    required this.description,
  });

  static const _head = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.bold,
    fontSize: 15,
    color: JobColors.border,
  );
  static const _body = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.bold,
    fontSize: 15,
    color: JobColors.border,
    height: 1.4,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: JobColors.panel,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Requirements:', style: _head),
          const SizedBox(height: 8),
          for (int i = 0; i < requirements.length; i++)
            Text('${i + 1}. ${requirements[i]}', style: _body),
          const SizedBox(height: 30),
          const Text('Description:', style: _head),
          const SizedBox(height: 8),
          Text(description, style: _body),
        ],
      ),
    );
  }
}