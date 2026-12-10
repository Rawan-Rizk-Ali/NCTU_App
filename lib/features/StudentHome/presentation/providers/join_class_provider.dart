
import 'package:flutter/material.dart';
import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/features/Class%20Management/domain/entities/class_entity.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/join_class_by_code_usecase.dart';

class JoinClassProvider extends ChangeNotifier {
  final JoinClassByCodeUseCase _joinClassUseCase;

  JoinClassProvider({
    required JoinClassByCodeUseCase joinClassUseCase,
  }) : _joinClassUseCase = joinClassUseCase;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<ClassEntity?> joinClass(String code) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final classEntity = await _joinClassUseCase(code.trim());
      return classEntity;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Could not join this class. Please try again.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
