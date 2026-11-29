import 'package:cloud_firestore/cloud_firestore.dart';

class Application {
  final String id;
  final String studentId;
  final String jobId;
  final String cvUrlSnapshot;
  final String status; // pending / shortlisted / rejected
  final DateTime appliedAt;

  Application({
    required this.id,
    required this.studentId,
    required this.jobId,
    required this.cvUrlSnapshot,
    required this.status,
    required this.appliedAt,
  });

  factory Application.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Application(
      id: doc.id,
      studentId: d['studentId'] ?? '',
      jobId: d['jobId'] ?? '',
      cvUrlSnapshot: d['cvUrlSnapshot'] ?? '',
      status: d['status'] ?? 'pending',
      appliedAt: (d['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'jobId': jobId,
      'cvUrlSnapshot': cvUrlSnapshot,
      'status': status,
      'appliedAt': Timestamp.fromDate(appliedAt),
    };
  }
}