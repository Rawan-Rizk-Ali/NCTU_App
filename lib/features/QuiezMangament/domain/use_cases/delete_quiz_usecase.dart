import '../repositories/quizzes_repository.dart';

class DeleteQuizUseCase {
  final QuizzesRepository repository;
  const DeleteQuizUseCase(this.repository);

  Future<void> call({required String classId, required String quizId}) {
    return repository.deleteQuiz(classId: classId, quizId: quizId);
  }
}