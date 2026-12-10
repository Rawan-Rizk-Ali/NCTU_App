import '../entities/quiz_entity.dart';
import '../repositories/quiz_taking_repository.dart';

class WatchStudentQuizzesUseCase {
  final QuizTakingRepository repository;
  const WatchStudentQuizzesUseCase(this.repository);

  Stream<List<QuizEntity>> call(String classId) =>
      repository.watchQuizzes(classId);
}