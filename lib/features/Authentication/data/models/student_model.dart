import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/student_entity.dart';

class StudentModel extends StudentEntity {
  const StudentModel({
    required super.uid,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.universityId,
    required super.code,
  });

  factory StudentModel.fromMap(Map<String, dynamic> map) => StudentModel(
        uid: map['uid'] ?? '',
        fullName: map['fullName'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        universityId: map['universityId'] ?? '',
        code: map['code'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'universityId': universityId,
        'code': code,
        'createdAt': FieldValue.serverTimestamp(),
      };
}