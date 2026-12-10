import '../entities/quiz_generation_request.dart';
import '../entities/quiz_question_entity.dart';

abstract class QuizGeneratorRepository {
  Future<List<QuizQuestionEntity>> generateQuestions(
    QuizGenerationRequest request,
  );
}