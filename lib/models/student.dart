import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id; // Firebase Auth uid
  final String name;
  final String majorOrJobTitle;
  final String country;
  final DateTime dateOfBirth;
  final String cvUrl;
  final String? description;
  final String email;

  Student({
    required this.id,
    required this.name,
    required this.majorOrJobTitle,
    required this.country,
    required this.dateOfBirth,
    required this.cvUrl,
    this.description,
    required this.email,
  });

  factory Student.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Student(
      id: doc.id,
      name: d['name'] ?? '',
      majorOrJobTitle: d['majorOrJobTitle'] ?? '',
      country: d['country'] ?? '',
      dateOfBirth: (d['dateOfBirth'] as Timestamp).toDate(),
      cvUrl: d['cvUrl'] ?? '',
      description: d['description'],
      email: d['email'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'majorOrJobTitle': majorOrJobTitle,
      'country': country,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'cvUrl': cvUrl,
      'description': description,
      'email': email,
    };
  }
}