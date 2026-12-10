import '../entities/quiz_entity.dart';
import '../entities/quiz_submission_entity.dart';

abstract class QuizTakingRepository {
  Stream<List<QuizEntity>> watchQuizzes(String classId);

  Stream<QuizSubmissionEntity?> watchMySubmission({
    required String classId,
    required String quizId,
    required String studentId,
  });

  Future<void> submitAnswers({
    required QuizEntity quiz,
    required String studentId,
    required String studentName,
    required Map<String, Object> answers,
    required int writtenCount,
  });

  /// questionId -> correctIndex (مسموح بعد التسليم فقط)
  Future<Map<String, int>> getAnswerKey({
    required String classId,
    required String quizId,
  });

  Future<void> saveScore({
    required String classId,
    required String quizId,
    required String studentId,
    required int mcqScore,
    required int mcqTotal,
  });
}