import 'package:cloud_firestore/cloud_firestore.dart';

class JobPosting {
  final String id;
  final String companyId;
  final String companyNameCopy;
  final String title;
  final String country;
  final String duration;
  final String arrangement; // onsite / remote / hybrid
  final String workHours;   // full time / part time / flexible
  final String compensation; // paid / unpaid
  final DateTime deadline;
  final String status; // pending / approved / rejected
  final DateTime createdAt;
  final String requirements; 
  final String description; 

  JobPosting({
    required this.id,
    required this.companyId,
    required this.companyNameCopy,
    required this.title,
    required this.country,
    required this.duration,
    required this.arrangement,
    required this.workHours,
    required this.compensation,
    required this.deadline,
    required this.status,
    required this.createdAt,
    required this.requirements, 
    required this.description,
  });

  factory JobPosting.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return JobPosting(
      id: doc.id,
      companyId: d['companyId'] ?? '',
      companyNameCopy: d['companyNameCopy'] ?? '',
      title: d['title'] ?? '',
      country: d['country'] ?? '',
      duration: d['duration'] ?? '',
      arrangement: d['arrangement'] ?? '',
      workHours: d['workHours'] ?? '',
      compensation: d['compensation'] ?? '',
      deadline: (d['deadline'] as Timestamp).toDate(),
      status: d['status'] ?? 'pending',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      requirements: d['requirements'] ?? '',
      description: d['description'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'companyId': companyId,
      'companyNameCopy': companyNameCopy,
      'title': title,
      'country': country,
      'duration': duration,
      'arrangement': arrangement,
      'workHours': workHours,
      'compensation': compensation,
      'deadline': Timestamp.fromDate(deadline),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'requirements': requirements,
      'description': description,
    };
  }
}