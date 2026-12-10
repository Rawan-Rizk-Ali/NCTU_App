import '../entities/quiz_entity.dart';
import '../entities/quiz_question_entity.dart';

abstract class QuizzesRepository {
  Future<String> createQuiz({
    required String classId,
    required String title,
    required int durationMinutes,
    required List<QuizQuestionEntity> questions,
  });

  Stream<List<QuizEntity>> watchClassQuizzes(String classId);

  Future<void> setQuizStatus({
    required String classId,
    required String quizId,
    required QuizStatus status,
  });

  Future<void> deleteQuiz({
    required String classId,
    required String quizId,
  });
}