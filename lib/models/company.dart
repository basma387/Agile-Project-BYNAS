import 'package:cloud_firestore/cloud_firestore.dart';

class Company {
  final String id; // Firebase Auth uid
  final String companyName;
  final String email;

  Company({required this.id, required this.companyName, required this.email});

  factory Company.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Company(
      id: doc.id,
      companyName: d['companyName'] ?? '',
      email: d['email'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {'companyName': companyName, 'email': email};
  }
}