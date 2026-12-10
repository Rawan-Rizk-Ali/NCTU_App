import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_failure.dart';

import '../../domain/use_cases/delete_class_usecase.dart';
import '../../domain/use_cases/update_class_usecase.dart';

class ClassSettingsProvider extends ChangeNotifier {
  final String classId;
  final UpdateClassUseCase _updateClass;
  final DeleteClassUseCase _deleteClass;

  ClassSettingsProvider({
    required this.classId,
    required UpdateClassUseCase updateClass,
    required DeleteClassUseCase deleteClass,
  })  : _updateClass = updateClass,
        _deleteClass = deleteClass;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> update({
    required String name,
    required String level,
    required String description,
  }) {
    return _run(() => _updateClass(
          classId: classId,
          name: name,
          level: level,
          description: description,
        ));
  }

  Future<bool> delete() => _run(() => _deleteClass(classId));

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppFailure catch (f) {
      _error = f.message;
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}