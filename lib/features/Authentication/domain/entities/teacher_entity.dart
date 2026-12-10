import 'user_entity.dart';

class TeacherEntity extends UserEntity {
  final String department;
  final String gender; // 'male' | 'female'
  final List<String> courses;

  const TeacherEntity({
    required super.uid,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.universityId,
    required super.code,
    required this.department,
    required this.gender,
    required this.courses,
  }) : super(role: 'teacher');
}