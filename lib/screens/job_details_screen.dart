import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/job_colors.dart';
import '../widget/company_logo_name.dart';
import '../widget/job_details_panel.dart';
import '../widget/job_info_row.dart';
import '../widget/job_title_header.dart';
import '../widget/neo_button.dart';
import '../widget/paid_chip.dart';
import '../models/job_posting.dart'; 

class JobDetailsScreen extends StatelessWidget {
  final String jobId;
  
  const JobDetailsScreen({super.key, required this.jobId});

  Future<void> _onApply(BuildContext context, JobPosting job) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to apply.')),
      );
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // 1. Fetch the student's profile to get their CV URL and Name
      final studentDoc = await FirebaseFirestore.instance.collection('students').doc(user.uid).get();
      final studentData = studentDoc.data();
      
      if (studentData == null || studentData['cvUrl'] == null || studentData['cvUrl'].toString().isEmpty) {
        throw Exception("Please complete your profile and upload a CV first.");
      }

      // 2. Save application to Firestore
      await FirebaseFirestore.instance.collection('applications').add({
        'jobId': jobId,
        'companyId': job.companyId,
        'studentId': user.uid,
        'studentName': studentData['name'],
        'cvUrl': studentData['cvUrl'],
        'status': 'none', 
        'appliedAt': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application submitted successfully ✅')),
        );
        Navigator.pop(context); // Go back to job board
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return 'CO';
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length == 1) {
      return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('job_postings').doc(jobId).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: JobColors.background,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            backgroundColor: JobColors.background,
            body: Center(child: Text('Job details not found.')),
          );
        }

        final job = JobPosting.fromFirestore(snapshot.data!);

        final List<String> requirementsList = job.requirements
            .split(RegExp(r',|\n')) 
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        final infoColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CompanyLogoName(
              initials: _getInitials(job.companyNameCopy), 
              name: job.companyNameCopy
            ),
            const SizedBox(height: 18),
            PaidChip(label: job.compensation), 
            const SizedBox(height: 6),
            JobInfoRow(label: 'Country', value: job.country),
            JobInfoRow(label: 'Arrangement', value: job.arrangement),
            JobInfoRow(label: 'Work Hours', value: job.workHours),
            const SizedBox(height: 14),
            NeoButton(
              text: 'Apply', 
              onPressed: () => _onApply(context, job),
            ),
          ],
        );

        final panel = JobDetailsPanel(
          requirements: requirementsList,
          description: job.description,
        );

        return Scaffold(
          backgroundColor: JobColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  JobTitleHeader(
                    title: job.title, 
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
                        if (c.maxWidth >= 560) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: infoColumn),
                              const SizedBox(width: 20),
                              Expanded(child: panel),
                            ],
                          );
                        }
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
      },
    );
  }
}