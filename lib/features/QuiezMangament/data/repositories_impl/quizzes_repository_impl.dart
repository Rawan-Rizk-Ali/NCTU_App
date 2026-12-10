import 'dart:async';

import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/errors/app_failure.dart';
import 'package:nctu_app/features/QuiezMangament/data/models/quiz_model.dart';

import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_question_entity.dart';
import '../../domain/repositories/quizzes_repository.dart';
import '../data_sources/quizzes_remote_data_source.dart';

class QuizzesRepositoryImpl implements QuizzesRepository {
  final QuizzesRemoteDataSource remote;
  const QuizzesRepositoryImpl(this.remote);

  @override
  Future<String> createQuiz({
    required String classId,
    required String title,
    required int durationMinutes,
    required List<QuizQuestionEntity> questions,
  }) {
    return _guard(
      () => remote.createQuiz(
        classId: classId,
        title: title,
        durationMinutes: durationMinutes,
        questions: questions,
      ),
    );
  }

@override
Stream<List<QuizEntity>> watchClassQuizzes(String classId) {
  final source = remote.watchClassQuizzes(classId);

  return source
      .transform(
        StreamTransformer<List<QuizModel>, List<QuizModel>>.fromHandlers(
          handleError: (error, stackTrace, sink) {
            sink.addError(_toFailure(error), stackTrace);
          },
        ),
      )
      .map<List<QuizEntity>>((quizzes) => quizzes);
}

  @override
  Future<void> setQuizStatus({
    required String classId,
    required String quizId,
    required QuizStatus status,
  }) {
    return _guard(
      () => remote.setQuizStatus(
        classId: classId,
        quizId: quizId,
        status: status,
      ),
    );
  }

  @override
  Future<void> deleteQuiz({
    required String classId,
    required String quizId,
  }) {
    return _guard(() => remote.deleteQuiz(classId: classId, quizId: quizId));
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw _toFailure(e);
    }
  }

  /// بتحوّل الـ Exceptions بتاعة الـ data لـ Failures للـ domain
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