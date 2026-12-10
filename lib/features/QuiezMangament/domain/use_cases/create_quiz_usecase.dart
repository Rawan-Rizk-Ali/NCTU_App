import 'package:nctu_app/core/errors/app_failure.dart';

import '../entities/quiz_question_entity.dart';
import '../repositories/quizzes_repository.dart';

class CreateQuizUseCase {
  final QuizzesRepository repository;
  const CreateQuizUseCase(this.repository);

  Future<String> call({
    required String classId,
    required String title,
    required int durationMinutes,
    required List<QuizQuestionEntity> questions,
  }) async {
    if (title.trim().isEmpty) {
      throw const ValidationFailure(message: 'Please enter the quiz title');
    }
    if (durationMinutes <= 0) {
      throw const ValidationFailure(
        message: 'Duration must be at least 1 minute',
      );
    }
    if (questions.isEmpty) {
      throw const ValidationFailure(message: 'Add at least one question');
    }

    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final number = i + 1;

      if (q.text.trim().isEmpty) {
        throw ValidationFailure(message: 'Question $number has no text');
      }

      if (q.isMcq) {
        if (q.options.length < 2 ||
            q.options.any((option) => option.trim().isEmpty)) {
          throw ValidationFailure(
            message: 'Question $number needs at least 2 filled options',
          );
        }
        final correct = q.correctIndex;
        if (correct == null || correct < 0 || correct >= q.options.length) {
          throw ValidationFailure(
            message: 'Choose the correct answer for question $number',
          );
        }
      }

      if (q.points <= 0) {
        throw ValidationFailure(
          message: 'Question $number must have at least 1 point',
        );
      }
    }

    return repository.createQuiz(
      classId: classId,
      title: title,
      durationMinutes: durationMinutes,
      questions: questions,
    );
  }
}