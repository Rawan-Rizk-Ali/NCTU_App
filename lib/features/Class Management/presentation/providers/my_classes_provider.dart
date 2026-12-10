import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import '../../domain/entities/class_entity.dart';
import '../../domain/use_cases/watch_my_classes_usecase.dart';

class MyClassesProvider extends ChangeNotifier {
  final WatchMyClassesUseCase _watchMyClasses;
  StreamSubscription<List<ClassEntity>>? _subscription;

  MyClassesProvider({required WatchMyClassesUseCase watchMyClasses})
      : _watchMyClasses = watchMyClasses {
    _listen();
  }

  List<ClassEntity> _classes = const [];
  bool _isLoading = true;
  String? _error;

  List<ClassEntity> get classes => _classes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _listen() {
    _subscription?.cancel();
    _isLoading = true;
    _error = null;

    _subscription = _watchMyClasses().listen(
      (list) {
        _classes = list;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _error = AppStrings.somethingWentWrong;
        notifyListeners();
      },
    );
  }

  void retry() {
    _listen();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}