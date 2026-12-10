import '../entities/teacher_entity.dart';
import '../repositories/auth_repository.dart';

class SignUpTeacherUseCase {
  final AuthRepository repository;
  const SignUpTeacherUseCase(this.repository);

  Future<TeacherEntity> call({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String universityId,
    required String code,
    required String department,
    required String gender,
    required List<String> courses,
  }) {
    return repository.signUpTeacher(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
      universityId: universityId,
      code: code,
      department: department,
      gender: gender,
      courses: courses,
    );
  }
}