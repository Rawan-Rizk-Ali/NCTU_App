import 'package:nctu_app/core/errors/app_failure.dart';

import '../entities/quiz_generation_request.dart';
import '../entities/quiz_question_entity.dart';
import '../repositories/quiz_generator_repository.dart';

class GenerateQuizQuestionsUseCase {
  static const int maxQuestions = 20;

  final QuizGeneratorRepository repository;
  const GenerateQuizQuestionsUseCase(this.repository);

  Future<List<QuizQuestionEntity>> call(QuizGenerationRequest request) async {
    if (request.topic.trim().length < 3) {
      throw const ValidationFailure(
        message: 'Describe the quiz topic (at least 3 characters)',
      );
    }
    if (request.questionCount < 1 || request.questionCount > maxQuestions) {
      throw const ValidationFailure(
        message: 'Choose between 1 and $maxQuestions questions',
      );
    }
    return repository.generateQuestions(request);
  }
}