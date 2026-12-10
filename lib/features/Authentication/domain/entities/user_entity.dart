abstract class UserEntity {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String universityId;
  final String code;
  final String role; // 'student' | 'teacher'

  const UserEntity({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.universityId,
    required this.code,
    required this.role,
  });

  bool get isTeacher => role == 'teacher';
  bool get isStudent => role == 'student';
}