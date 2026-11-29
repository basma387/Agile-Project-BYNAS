import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student.dart';
import '../models/company.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Student?> getStudent(String uid) async {
    final doc = await _db.collection('students').doc(uid).get();
    return doc.exists ? Student.fromFirestore(doc) : null;
  }

  Future<Company?> getCompany(String uid) async {
    final doc = await _db.collection('companies').doc(uid).get();
    return doc.exists ? Company.fromFirestore(doc) : null;
  }

  Future<void> updateStudentProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('students').doc(uid).update(data);
  }
}