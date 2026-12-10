import '../entities/quiz_entity.dart';
import '../repositories/quizzes_repository.dart';

class WatchClassQuizzesUseCase {
  final QuizzesRepository repository;
  const WatchClassQuizzesUseCase(this.repository);

  Stream<List<QuizEntity>> call(String classId) {
    return repository.watchClassQuizzes(classId);
  }
}