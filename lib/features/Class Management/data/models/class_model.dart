import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/class_entity.dart';

class ClassModel extends ClassEntity {
  const ClassModel({
    required super.id,
    required super.name,
    required super.level,
    required super.description,
    required super.joinCode,
    required super.teacherId,
    super.teacherName,
    super.studentsCount,
    super.sessionsCount,
    super.createdAt,
  });

  factory ClassModel.fromMap(String id, Map<String, dynamic> map) {
    return ClassModel(
      id: id,
      name: map['name'] as String? ?? '',
      level: map['level'] as String? ?? '',
      description: map['description'] as String? ?? '',
      joinCode: map['joinCode'] as String? ?? '',
      teacherId: map['teacherId'] as String? ?? '',
      teacherName: map['teacherName'] as String? ?? '',
      studentsCount: (map['studentsCount'] as num?)?.toInt() ?? 0,
      sessionsCount: (map['sessionsCount'] as num?)?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'level': level,
        'description': description,
        'joinCode': joinCode,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'studentsCount': studentsCount,
        'sessionsCount': sessionsCount,
        'createdAt': FieldValue.serverTimestamp(),
      };
}