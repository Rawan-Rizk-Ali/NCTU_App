import '../entities/quiz_submission_entity.dart';

abstract class QuizResultsRepository {
  Stream<List<QuizSubmissionEntity>> watchSubmissions({
    required String classId,
    required String quizId,
  });
}