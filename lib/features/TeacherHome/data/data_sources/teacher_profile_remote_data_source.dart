import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/teacher_profile.dart';

class TeacherProfileRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  TeacherProfileRemoteDataSource({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Future<TeacherProfile> getProfile() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No logged in user');
    }

    // بنقرأ من users بس (مفيش teachers تاني)
    final doc = await _firestore.collection('users').doc(user.uid).get();

    if (!doc.exists || doc.data() == null) {
      throw Exception('User profile not found');
    }

    final data = doc.data()!;

    return TeacherProfile(
      name: (data['fullName'] ?? data['name'] ?? '').toString(),
      email: (data['email'] ?? user.email ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      universityId: (data['universityId'] ?? '').toString(),
      code: (data['code'] ?? '').toString(),
      department: (data['department'] ?? '').toString(),
      gender: (data['gender'] ?? 'male').toString(),
      courses: (data['courses'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
    Future<void> updateProfile({
    required String name,
    required String phone,
    required String department,
    required String gender,
    required List<String> courses,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No logged in user');
    }

    await _firestore.collection('users').doc(user.uid).update({
      'fullName': name.trim(),
      'phone': phone.trim(),
      'department': department.trim(),
      'gender': gender,
      'courses': courses,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}