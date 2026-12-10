import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/errors/app_failure.dart';

import '../../domain/entities/quiz_generation_request.dart';
import '../../domain/entities/quiz_question_entity.dart';
import '../../domain/use_cases/create_quiz_usecase.dart';
import '../../domain/use_cases/generate_quiz_questions_usecase.dart';
import '../models/question_draft.dart';

enum CreateQuizStage { setup, editing }

enum QuestionSource { manual, ai }

class CreateQuizProvider extends ChangeNotifier {
  static const List<int> durationOptions = [10, 15, 20, 30, 45, 60];
  static const int minQuestions = 1;
  static const int maxQuestions = GenerateQuizQuestionsUseCase.maxQuestions;

  final String classId;
  final CreateQuizUseCase _createQuiz;
  final GenerateQuizQuestionsUseCase _generateQuestions;

  CreateQuizProvider({
    required this.classId,
    required CreateQuizUseCase createQuiz,
    required GenerateQuizQuestionsUseCase generateQuestions,
  })  : _createQuiz = createQuiz,
        _generateQuestions = generateQuestions;

  final List<QuestionDraft> _drafts = [];

  CreateQuizStage _stage = CreateQuizStage.setup;
  QuestionSource _source = QuestionSource.ai;
  QuizFormat _format = QuizFormat.mcq;
  QuizDifficulty _difficulty = QuizDifficulty.medium;
  int _questionCount = 5;
  int _durationMinutes = 20;
  String _title = '';
  String _topic = '';

  bool _isGenerating = false;
  bool _isSaving = false;
  String? _errorMessage;
  bool _disposed = false;

  CreateQuizStage get stage => _stage;
  QuestionSource get source => _source;
  QuizFormat get format => _format;
  QuizDifficulty get difficulty => _difficulty;
  int get questionCountSetting => _questionCount;
  int get durationMinutes => _durationMinutes;
  String get title => _title;
  String get topic => _topic;

  UnmodifiableListView<QuestionDraft> get questions =>
      UnmodifiableListView(_drafts);
  int get questionCount => _drafts.length;

  bool get isGenerating => _isGenerating;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  QuizQuestionType get _defaultType => _format == QuizFormat.written
      ? QuizQuestionType.written
      : QuizQuestionType.mcq;

  // ---------- Setup ----------

  void setSource(QuestionSource value) {
    if (_source == value) return;
    _source = value;
    notifyListeners();
  }

  void setFormat(QuizFormat value) {
    if (_format == value) return;
    _format = value;
    notifyListeners();
  }

  void setDifficulty(QuizDifficulty value) {
    if (_difficulty == value) return;
    _difficulty = value;
    notifyListeners();
  }

  void setQuestionCount(int value) {
    final next = value.clamp(minQuestions, maxQuestions);
    if (_questionCount == next) return;
    _questionCount = next;
    notifyListeners();
  }

  void setDuration(int minutes) {
    if (_durationMinutes == minutes) return;
    _durationMinutes = minutes;
    notifyListeners();
  }

  /// بتنقل لخطوة المراجعة. بترجّع true لو نجحت
  Future<bool> start({required String title, required String topic}) async {
    if (_isGenerating) return false;

    _errorMessage = null;
    _title = title.trim();
    _topic = topic.trim();

    if (_title.isEmpty) {
      _errorMessage = AppStrings.enterQuizTitle;
      notifyListeners();
      return false;
    }

    if (_source == QuestionSource.manual) {
      _replaceDrafts(
        List.generate(_questionCount, (_) => QuestionDraft(type: _defaultType)),
      );
      _stage = CreateQuizStage.editing;
      notifyListeners();
      return true;
    }

    _isGenerating = true;
    notifyListeners();

    try {
      final questions = await _generateQuestions(
        QuizGenerationRequest(
          topic: _topic,
          questionCount: _questionCount,
          difficulty: _difficulty,
          format: _format,
        ),
      );
      _replaceDrafts(questions.map(QuestionDraft.fromEntity).toList());
      _stage = CreateQuizStage.editing;
      return true;
    } on AppFailure catch (failure) {
      _errorMessage = failure.message;
      return false;
    } catch (_) {
      _errorMessage = AppStrings.somethingWentWrong;
      return false;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  void backToSetup() {
    if (_stage == CreateQuizStage.setup || _isSaving) return;
    _replaceDrafts(const []);
    _stage = CreateQuizStage.setup;
    notifyListeners();
  }

  // ---------- Editing ----------

  void addQuestion() {
    _drafts.add(QuestionDraft(type: _defaultType));
    notifyListeners();
  }

  void removeQuestion(QuestionDraft draft) {
    if (_drafts.length <= 1) return;
    if (!_drafts.remove(draft)) return;
    notifyListeners();
    _disposeLater([draft]);
  }

  /// بترجّع true لو الكويز اتنشر
  Future<bool> publish(String title) async {
    if (_isSaving) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _createQuiz(
        classId: classId,
        title: title,
        durationMinutes: _durationMinutes,
        questions: _drafts.map((q) => q.toEntity()).toList(growable: false),
      );
      return true;
    } on AppFailure catch (failure) {
      _errorMessage = failure.message;
      return false;
    } catch (_) {
      _errorMessage = null;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // ---------- Internals ----------

  void _replaceDrafts(List<QuestionDraft> next) {
    final old = List<QuestionDraft>.of(_drafts);
    _drafts
      ..clear()
      ..addAll(next);
    _disposeLater(old);
  }

  /// بنقفل الـ controllers بعد ما الفريم يخلص، لأن الكروت القديمة لسه على الشاشة لحظتها
  void _disposeLater(List<QuestionDraft> drafts) {
    if (drafts.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final draft in drafts) {
        draft.dispose();
      }
    });
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final draft in _drafts) {
      draft.dispose();
    }
    super.dispose();
  }
}