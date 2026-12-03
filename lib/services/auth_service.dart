import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  /// Register a student: creates Auth user + students/{uid} doc.
  Future<void> registerStudent({
    required String email,
    required String password,
    required Map<String, dynamic> profile,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await _db.collection('students').doc(cred.user!.uid).set(profile);
  }

  /// Register a company: creates Auth user + companies/{uid} doc.
  Future<void> registerCompany({
    required String email,
    required String password,
    required String companyName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await _db.collection('companies').doc(cred.user!.uid).set({
      'companyName': companyName,
      'email': email,
    });
  }

  /// Career office is a single fixed account — create it manually in Firebase Console
  /// (Auth tab) and in the `careerOffice` collection with a document ID like "office-1".
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  /// Determine which role the current user belongs to by checking collections.
  Future<String?> getCurrentRole() async {
    final uid = currentUser?.uid;
    if (uid == null) return null;
    if ((await _db.collection('students').doc(uid).get()).exists) return 'student';
    if ((await _db.collection('companies').doc(uid).get()).exists) return 'company';
    if ((await _db.collection('careerOffice').doc(uid).get()).exists) return 'office';
    return null;
  }
}