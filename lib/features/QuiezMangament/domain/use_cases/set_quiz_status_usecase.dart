import '../entities/quiz_entity.dart';
import '../repositories/quizzes_repository.dart';

class SetQuizStatusUseCase {
  final QuizzesRepository repository;
  const SetQuizStatusUseCase(this.repository);

  Future<void> call({
    required String classId,
    required String quizId,
    required QuizStatus status,
  }) {
    return repository.setQuizStatus(
      classId: classId,
      quizId: quizId,
      status: status,
    );
  }
}