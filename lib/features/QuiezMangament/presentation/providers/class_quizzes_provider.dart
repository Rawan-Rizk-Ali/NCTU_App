import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_failure.dart';

import '../../domain/entities/quiz_entity.dart';
import '../../domain/use_cases/watch_student_quizzes_usecase.dart';

class ClassQuizzesProvider extends ChangeNotifier {
  final String classId;
  final WatchStudentQuizzesUseCase _watchQuizzes;

  ClassQuizzesProvider({
    required this.classId,
    required WatchStudentQuizzesUseCase watchQuizzes,
  }) : _watchQuizzes = watchQuizzes {
    _listen();
  }

  StreamSubscription<List<QuizEntity>>? _sub;
  List<QuizEntity> _quizzes = [];
  bool _isLoading = true;
  String? _error;

  List<QuizEntity> get quizzes => _quizzes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _listen() {
    _sub = _watchQuizzes(classId).listen(
      (list) {
        _quizzes = list;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e is AppFailure ? e.message : 'Could not load quizzes';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void retry() {
    _isLoading = true;
    _error = null;
    notifyListeners();
    _sub?.cancel();
    _listen();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}