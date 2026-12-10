import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_submission_entity.dart';
import '../../domain/use_cases/watch_my_submission_usecase.dart';
import '../../domain/use_cases/watch_student_quizzes_usecase.dart';

class StudentQuizzesProvider extends ChangeNotifier {
  final String classId;
  final String studentId;
  final WatchStudentQuizzesUseCase _watchQuizzes;
  final WatchMySubmissionUseCase _watchMine;

  StudentQuizzesProvider({
    required this.classId,
    required this.studentId,
    required WatchStudentQuizzesUseCase watchQuizzes,
    required WatchMySubmissionUseCase watchMine,
  })  : _watchQuizzes = watchQuizzes,
        _watchMine = watchMine {
    _listen();
  }

  StreamSubscription<List<QuizEntity>>? _quizzesSub;
  final Map<String, StreamSubscription<QuizSubmissionEntity?>> _mineSubs = {};

  List<QuizEntity> _quizzes = [];
  final Map<String, QuizSubmissionEntity> _submissions = {};
  bool _isLoading = true;
  String? _error;
  bool _disposed = false;

  List<QuizEntity> get quizzes => _quizzes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  QuizSubmissionEntity? submissionFor(String quizId) => _submissions[quizId];

  void _listen() {
    _quizzesSub = _watchQuizzes(classId).listen(
      (list) {
        _quizzes = list;
        _isLoading = false;
        _error = null;

        for (final quiz in list) {
          _mineSubs.putIfAbsent(
            quiz.id,
            () => _watchMine(
              classId: classId,
              quizId: quiz.id,
              studentId: studentId,
            ).listen(
              (s) {
                if (s == null) {
                  _submissions.remove(quiz.id);
                } else {
                  _submissions[quiz.id] = s;
                }
                notifyListeners();
              },
              onError: (_) {},
            ),
          );
        }
        notifyListeners();
      },
      onError: (_) {
        _error = 'Could not load quizzes';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void retry() {
    _isLoading = true;
    _error = null;
    notifyListeners();
    _quizzesSub?.cancel();
    _listen();
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _quizzesSub?.cancel();
    for (final s in _mineSubs.values) {
      s.cancel();
    }
    super.dispose();
  }
}