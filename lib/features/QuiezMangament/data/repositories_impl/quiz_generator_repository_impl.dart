import 'package:nctu_app/core/errors/error_mapper.dart';

import '../../domain/entities/quiz_generation_request.dart';
import '../../domain/entities/quiz_question_entity.dart';
import '../../domain/repositories/quiz_generator_repository.dart';
import '../data_sources/quiz_ai_remote_data_source.dart';

class QuizGeneratorRepositoryImpl implements QuizGeneratorRepository {
  final QuizAiRemoteDataSource remote;
  const QuizGeneratorRepositoryImpl(this.remote);

  @override
  Future<List<QuizQuestionEntity>> generateQuestions(
    QuizGenerationRequest request,
  ) async {
    try {
      return await remote.generateQuestions(request);
    } catch (e) {
      throw mapToFailure(e);
    }
  }
}