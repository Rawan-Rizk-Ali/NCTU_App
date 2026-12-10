import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_failure.dart';

import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_question_entity.dart';
import '../../domain/entities/quiz_submission_entity.dart';
import '../../domain/use_cases/submit_quiz_usecase.dart';

class TakeQuizProvider extends ChangeNotifier {
  final QuizEntity quiz;
  final String studentId;
  final String studentName;
  final SubmitQuizUseCase _submitQuiz;

  TakeQuizProvider({
    required this.quiz,
    required this.studentId,
    required this.studentName,
    required SubmitQuizUseCase submitQuiz,
  })  : _submitQuiz = submitQuiz,
        _deadline = DateTime.now().add(Duration(minutes: quiz.durationMinutes)) {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  final DateTime _deadline;
  Timer? _ticker;

  int _index = 0;
  final Map<String, Object> _answers = {};
  bool _isSubmitting = false;
  bool _timeUpTried = false;
  QuizSubmissionEntity? _result;
  String? _error;
  bool _disposed = false;

  int get index => _index;
  int get total => quiz.questions.length;
  bool get isLast => _index == total - 1;
  bool get isFirst => _index == 0;
  QuizQuestionEntity get current => quiz.questions[_index];

  bool get isSubmitting => _isSubmitting;
  bool get isFinished => _result != null;
  QuizSubmissionEntity? get result => _result;
  String? get error => _error;

  Duration get remaining {
    final r = _deadline.difference(DateTime.now());
    return r.isNegative ? Duration.zero : r;
  }

  Object? answerFor(String questionId) => _answers[questionId];

  void selectOption(String questionId, int optionIndex) {
    _answers[questionId] = optionIndex;
    notifyListeners();
  }

  void setText(String questionId, String text) {
    final t = text.trim();
    if (t.isEmpty) {
      _answers.remove(questionId);
    } else {
      _answers[questionId] = t;
    }
  }

  void next() {
    if (isLast) return;
    _index++;
    notifyListeners();
  }

  void previous() {
    if (isFirst) return;
    _index--;
    notifyListeners();
  }

  void _tick() {
    if (_result != null) return;
    if (remaining == Duration.zero && !_timeUpTried) {
      _timeUpTried = true; // التسليم التلقائي مرة واحدة بس
      submit();
      return;
    }
    notifyListeners();
  }

  Future<void> submit() async {
    if (_isSubmitting || _result != null) return;

    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      _result = await _submitQuiz(
        quiz: quiz,
        studentId: studentId,
        studentName: studentName,
        answers: Map<String, Object>.of(_answers),
      );
      _ticker?.cancel();
    } on AppFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Something went wrong. Please try again';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    super.dispose();
  }
}