import '../entities/quiz_submission_entity.dart';
import '../repositories/quiz_results_repository.dart';

class WatchQuizSubmissionsUseCase {
  final QuizResultsRepository repository;
  const WatchQuizSubmissionsUseCase(this.repository);

  Stream<List<QuizSubmissionEntity>> call({
    required String classId,
    required String quizId,
  }) =>
      repository.watchSubmissions(classId: classId, quizId: quizId);
}