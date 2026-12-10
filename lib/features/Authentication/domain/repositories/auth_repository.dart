import '../entities/student_entity.dart';
import '../entities/teacher_entity.dart';
import '../entities/user_entity.dart';


abstract class AuthRepository {
  Future<StudentEntity> signUpStudent({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String universityId,
    required String code,
  });

  Future<TeacherEntity> signUpTeacher({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String universityId,
    required String code,
    required String department,
    required String gender,
    required List<String> courses,
  });

  Future<UserEntity> signIn({required String email, required String password});
  Future<UserEntity?> getCurrentUser();
  Future<void> signOut();
}