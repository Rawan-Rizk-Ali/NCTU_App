import '../repositories/teacher_home_repository.dart';

class UpdateTeacherProfile {
  final TeacherHomeRepository repository;

  const UpdateTeacherProfile(this.repository);

  Future<void> call({
    required String name,
    required String phone,
    required String department,
    required String gender,
    required List<String> courses,
  }) {
    return repository.updateProfile(
      name: name,
      phone: phone,
      department: department,
      gender: gender,
      courses: courses,
    );
  }
}