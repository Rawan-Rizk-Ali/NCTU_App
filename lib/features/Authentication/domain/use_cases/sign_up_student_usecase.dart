import '../entities/student_entity.dart';
import '../repositories/auth_repository.dart';

class SignUpStudentUseCase {
  final AuthRepository repository;
  const SignUpStudentUseCase(this.repository);

  Future<StudentEntity> call({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String universityId,
    required String code,
  }) {
    return repository.signUpStudent(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
      universityId: universityId,
      code: code,
    );
  }
}