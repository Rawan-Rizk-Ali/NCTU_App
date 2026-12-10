import '../entities/quiz_submission_entity.dart';
import '../repositories/quiz_taking_repository.dart';

class WatchMySubmissionUseCase {
  final QuizTakingRepository repository;
  const WatchMySubmissionUseCase(this.repository);

  Stream<QuizSubmissionEntity?> call({
    required String classId,
    required String quizId,
    required String studentId,
  }) =>
      repository.watchMySubmission(
        classId: classId,
        quizId: quizId,
        studentId: studentId,
      );
}