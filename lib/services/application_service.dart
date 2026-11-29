import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/application.dart';

class ApplicationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> applyToJob({
    required String studentId,
    required String jobId,
    required String cvUrl,
  }) async {
    await _db.collection('applications').add({
      'studentId': studentId,
      'jobId': jobId,
      'cvUrlSnapshot': cvUrl,
      'status': 'pending',
      'appliedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Company: all applicants for one job.
  Stream<List<Application>> getApplicants(String jobId) {
    return _db
        .collection('applications')
        .where('jobId', isEqualTo: jobId)
        .snapshots()
        .map((s) => s.docs.map((d) => Application.fromFirestore(d)).toList());
  }

  /// Company: shortlist / reject.
  Future<void> setApplicationStatus(String appId, String status) async {
    await _db.collection('applications').doc(appId).update({'status': status});
  }
}