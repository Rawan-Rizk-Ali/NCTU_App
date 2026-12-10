import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/errors/app_failure.dart';
import 'package:nctu_app/features/QuiezMangament/domain/entities/quiz_entity.dart';
import 'package:nctu_app/features/QuiezMangament/domain/use_cases/watch_class_quizzes_usecase.dart';

import '../../domain/entities/session_entity.dart';
import '../../domain/use_cases/start_session_usecase.dart';

class StartAttendanceProvider extends ChangeNotifier {
  final String classId;
  final StartSessionUseCase _startSession;
  final WatchClassQuizzesUseCase _watchQuizzes;

  StartAttendanceProvider({
    required this.classId,
    required StartSessionUseCase startSession,
    required WatchClassQuizzesUseCase watchQuizzes,
  })  : _startSession = startSession,
        _watchQuizzes = watchQuizzes;

  SessionMode _mode = SessionMode.punchIn;
  int _durationMinutes = 2;
  int _radiusMeters = 50;
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  StreamSubscription<List<QuizEntity>>? _quizzesSub;
  List<QuizEntity> _quizzes = const [];
  bool _quizzesLoading = false;
  String? _quizzesError;
  String? _selectedQuizId;

  SessionMode get mode => _mode;
  int get durationMinutes => _durationMinutes;
  int get radiusMeters => _radiusMeters;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<QuizEntity> get quizzes => _quizzes;
  bool get quizzesLoading => _quizzesLoading;
  String? get quizzesError => _quizzesError;
  String? get selectedQuizId => _selectedQuizId;

  QuizEntity? get selectedQuiz {
    for (final quiz in _quizzes) {
      if (quiz.id == _selectedQuizId) return quiz;
    }
    return null;
  }

  void setMode(SessionMode v) {
    if (_mode == v) return;
    _mode = v;
    if (v == SessionMode.quiz) _listenQuizzes();
    notifyListeners();
  }

  void setDuration(int minutes) {
    _durationMinutes = minutes;
    notifyListeners();
  }

  void setRadius(int meters) {
    _radiusMeters = meters;
    notifyListeners();
  }

  void selectQuiz(String quizId) {
    if (_selectedQuizId == quizId) return;
    _selectedQuizId = quizId;
    notifyListeners();
  }

  /// بنبدأ نسمع للكويزات أول ما الدكتور يختار مود Quiz (مرة واحدة)
  void _listenQuizzes() {
    if (_quizzesSub != null) return;

    _quizzesLoading = true;
    _quizzesSub = _watchQuizzes(classId).listen(
      (list) {
        _quizzes = list;
        _quizzesLoading = false;
        _quizzesError = null;
        if (selectedQuiz == null) _selectedQuizId = null;
        notifyListeners();
      },
      onError: (Object e) {
        _quizzesError = e is AppFailure ? e.message : AppStrings.quizzesLoadFailed;
        _quizzesLoading = false;
        notifyListeners();
      },
    );
  }

  Future<SessionEntity?> start({
    required String classId,
    required String className,
    required String teacherId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final quiz = _mode == SessionMode.quiz ? selectedQuiz : null;

      return await _startSession(
        classId: classId,
        className: className,
        teacherId: teacherId,
        mode: _mode,
        radiusMeters: _radiusMeters,
        durationSeconds: _durationMinutes * 60,
        quizId: quiz?.id,
        quizTitle: quiz?.title,
      );
    } on AppFailure catch (f) {
      _error = f.message;
    } on AppException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Something went wrong. Please try again';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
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
    super.dispose();
  }
}