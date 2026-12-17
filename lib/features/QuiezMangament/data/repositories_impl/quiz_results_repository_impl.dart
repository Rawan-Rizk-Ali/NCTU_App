import 'dart:async';

import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/errors/app_failure.dart';

import '../../domain/entities/quiz_submission_entity.dart';
import '../../domain/repositories/quiz_results_repository.dart';
import '../data_sources/quiz_results_remote_data_source.dart';

class QuizResultsRepositoryImpl implements QuizResultsRepository {
  final QuizResultsRemoteDataSource remote;
  const QuizResultsRepositoryImpl(this.remote);

  @override
  Stream<List<QuizSubmissionEntity>> watchSubmissions({
    required String classId,
    required String quizId,
  }) {
    return remote
        .watchSubmissions(classId, quizId)
        .map<List<QuizSubmissionEntity>>((list) => list)
        .transform(
          StreamTransformer<List<QuizSubmissionEntity>,
              List<QuizSubmissionEntity>>.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(_toFailure(error), stackTrace);
            },
          ),
        );
  }
  Object _toFailure(Object error) {
    if (error is AppFailure) return error;
    if (error is NetworkException) {
      return NetworkFailure(message: error.message, code: error.code);
    }
    if (error is PermissionException) {
      return PermissionFailure(message: error.message, code: error.code);
    }
    if (error is ServerException) {
      return ServerFailure(message: error.message, code: error.code);
    }
    if (error is CacheException) {
      return CacheFailure(message: error.message, code: error.code);
    }
    if (error is AppException) {
      return UnexpectedFailure(message: error.message, code: error.code);
    }
    return const UnexpectedFailure();
  }
}