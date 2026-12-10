import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/errors/app_failure.dart';
import 'package:nctu_app/features/Authentication/data/data_sources/data_source.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
import 'package:nctu_app/features/Authentication/domain/entities/teacher_entity.dart';
import 'package:nctu_app/features/Authentication/domain/entities/user_entity.dart';
import 'package:nctu_app/features/Authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  const AuthRepositoryImpl(this.remote);

  @override
  Future<StudentEntity> signUpStudent({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String universityId,
    required String code,
  }) {
    return _guard(() => remote.signUpStudent(
          fullName: fullName,
          email: email,
          password: password,
          phone: phone,
          universityId: universityId,
          code: code,
        ));
  }

  @override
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
  }) {
    return _guard(() => remote.signUpTeacher(
          fullName: fullName,
          email: email,
          password: password,
          phone: phone,
          universityId: universityId,
          code: code,
          department: department,
          gender: gender,
          courses: courses,
        ));
  }

  @override
  Future<UserEntity> signIn({
    required String email,
    required String password,
  }) {
    return _guard(() => remote.signIn(email: email, password: password));
  }

  @override
  Future<UserEntity?> getCurrentUser() => _guard(remote.getCurrentUser);

  @override
  Future<void> signOut() => _guard(remote.signOut);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message, code: e.code);
    } on PermissionException catch (e) {
      throw PermissionFailure(message: e.message, code: e.code);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, code: e.code);
    } on CacheException catch (e) {
      throw CacheFailure(message: e.message, code: e.code);
    } on AppException catch (e) {
      throw UnexpectedFailure(message: e.message, code: e.code);
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }
}