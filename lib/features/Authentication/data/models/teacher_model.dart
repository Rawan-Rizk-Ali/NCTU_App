import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/teacher_entity.dart';

class TeacherModel extends TeacherEntity {
  const TeacherModel({
    required super.uid,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.universityId,
    required super.code,
    required super.department,
    required super.gender,
    required super.courses,
  });

  factory TeacherModel.fromMap(Map<String, dynamic> map) => TeacherModel(
        uid: map['uid'] ?? '',
        fullName: map['fullName'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        universityId: map['universityId'] ?? '',
        code: map['code'] ?? '',
        department: map['department'] ?? '',
        gender: map['gender'] ?? '',
        courses: List<String>.from(map['courses'] ?? const []),
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'universityId': universityId,
        'code': code,
        'department': department,
        'gender': gender,
        'courses': courses,
        'createdAt': FieldValue.serverTimestamp(),
      };
}