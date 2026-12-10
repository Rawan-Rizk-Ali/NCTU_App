
class TeacherProfile {
  final String name;
  final String email;
  final String phone;
  final String universityId;
  final String code;
  final String department;
  final String gender;
  final List<String> courses;

  const TeacherProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.universityId,
    required this.code,
    required this.department,
    required this.gender,
    required this.courses,
  });
}
