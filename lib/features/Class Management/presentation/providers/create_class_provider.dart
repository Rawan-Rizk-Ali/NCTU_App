import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import '../../domain/entities/class_entity.dart';
import '../../domain/entities/level_options.dart';
import '../../domain/use_cases/create_class_usecase.dart';

class CreateClassProvider extends ChangeNotifier {
  final CreateClassUseCase _createClass;

  CreateClassProvider({required CreateClassUseCase createClass})
      : _createClass = createClass;

  String _level = LevelOptions.all.first;
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  String get level => _level;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setLevel(String value) {
    if (_level == value) return;
    _level = value;
    _notify();
  }

  Future<ClassEntity?> submit({
    required String name,
    required String description,
  }) async {
    if (_isLoading) return null;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      final created = await _createClass(
        name: name.trim(),
        level: _level,
        description: description.trim(),
      );
      _isLoading = false;
      _notify();
      return created;
    } catch (_) {
      _isLoading = false;
      _error = AppStrings.createClassFailed;
      _notify();
      return null;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}