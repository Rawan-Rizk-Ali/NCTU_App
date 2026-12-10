import 'user_entity.dart';

class StudentEntity extends UserEntity {
  const StudentEntity({
    required super.uid,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.universityId,
    required super.code,
  }) : super(role: 'student');
}