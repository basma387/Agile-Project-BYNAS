import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/job_posting.dart';

class JobService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Approved and not expired — what students see.
  Stream<List<JobPosting>> getActiveJobs() {
    return _db
        .collection('jobPostings')
        .where('status', isEqualTo: 'approved')
        .where('deadline', isGreaterThan: Timestamp.now())
        .orderBy('deadline')
        .snapshots()
        .map((s) => s.docs.map((d) => JobPosting.fromFirestore(d)).toList());
  }

  /// Career office: all postings by status, optional country search.
  Stream<List<JobPosting>> getJobsByStatus(String status, {String? country}) {
    Query q = _db.collection('jobPostings').where('status', isEqualTo: status);
    if (country != null && country.isNotEmpty) {
      q = q.where('country', isEqualTo: country);
    }
    return q.snapshots().map(
        (s) => s.docs.map((d) => JobPosting.fromFirestore(d)).toList());
  }

  /// Company: their own postings.
  Stream<List<JobPosting>> getCompanyJobs(String companyId) {
    return _db
        .collection('jobPostings')
        .where('companyId', isEqualTo: companyId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => JobPosting.fromFirestore(d)).toList());
  }

  Future<void> createJob(JobPosting job) async {
    await _db.collection('jobPostings').add(job.toFirestore());
  }

  /// Career office approves/rejects.
  Future<void> setJobStatus(String jobId, String status) async {
    await _db.collection('jobPostings').doc(jobId).update({'status': status});
  }

  Future<void> deleteJob(String jobId) async {
    await _db.collection('jobPostings').doc(jobId).delete();
  }
}