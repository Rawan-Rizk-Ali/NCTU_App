import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_failure.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/use_cases/sign_in_usecase.dart';
import '../../domain/use_cases/sign_out_usecase.dart';
import '../../domain/use_cases/sign_up_student_usecase.dart';
import '../../domain/use_cases/sign_up_teacher_usecase.dart';

class AuthProvider extends ChangeNotifier {
  final SignInUseCase _signInUseCase;
  final SignUpStudentUseCase _signUpStudentUseCase;
  final SignUpTeacherUseCase _signUpTeacherUseCase;
  final SignOutUseCase _signOutUseCase;
  final AuthRepository _repository;

  AuthProvider({
    required SignInUseCase signInUseCase,
    required SignUpStudentUseCase signUpStudentUseCase,
    required SignUpTeacherUseCase signUpTeacherUseCase,
    required SignOutUseCase signOutUseCase,
    required AuthRepository repository,
  })  : _signInUseCase = signInUseCase,
        _signUpStudentUseCase = signUpStudentUseCase,
        _signUpTeacherUseCase = signUpTeacherUseCase,
        _signOutUseCase = signOutUseCase,
        _repository = repository;

  UserEntity? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserEntity? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  Future<bool> signIn({required String email, required String password}) {
    return _run(() async {
      _user = await _signInUseCase(email: email, password: password);
    });
  }

  Future<bool> signUpStudent({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String universityId,
    required String code,
  }) {
    return _run(() async {
      _user = await _signUpStudentUseCase(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        universityId: universityId,
        code: code,
      );
    });
  }

  Future<bool> signUpTeacher({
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
    return _run(() async {
      _user = await _signUpTeacherUseCase(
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
    });
  }

  Future<void> loadCurrentUser() async {
    await _run(() async {
      _user = await _repository.getCurrentUser();
    });
  }

  Future<void> signOut() async {
    await _run(() async {
      await _signOutUseCase();
      _user = null;
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on AppFailure catch (f) {
      _errorMessage = f.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}