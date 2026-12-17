import 'dart:async';

import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/errors/app_failure.dart';

import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_submission_entity.dart';
import '../../domain/repositories/quiz_taking_repository.dart';
import '../data_sources/quiz_taking_remote_data_source.dart';

class QuizTakingRepositoryImpl implements QuizTakingRepository {
  final QuizTakingRemoteDataSource remote;
  const QuizTakingRepositoryImpl(this.remote);

  @override
  Stream<List<QuizEntity>> watchQuizzes(String classId) {
    return _mapFailures<List<QuizEntity>>(remote.watchQuizzes(classId));
  }

  @override
  Stream<QuizSubmissionEntity?> watchMySubmission({
    required String classId,
    required String quizId,
    required String studentId,
  }) {
    return _mapFailures<QuizSubmissionEntity?>(
      remote.watchMySubmission(classId, quizId, studentId),
    );
  }

  @override
  Future<void> submitAnswers({
    required QuizEntity quiz,
    required String studentId,
    required String studentName,
    required Map<String, Object> answers,
    required int writtenCount,
  }) {
    return _guard(
      () => remote.submitAnswers(
        quiz: quiz,
        studentId: studentId,
        studentName: studentName,
        answers: answers,
        writtenCount: writtenCount,
      ),
    );
  }

  @override
  Future<Map<String, int>> getAnswerKey({
    required String classId,
    required String quizId,
  }) {
    return _guard(() => remote.getAnswerKey(classId, quizId));
  }

  @override
  Future<void> saveScore({
    required String classId,
    required String quizId,
    required String studentId,
    required int mcqScore,
    required int mcqTotal,
  }) {
    return _guard(
      () => remote.saveScore(
        classId: classId,
        quizId: quizId,
        studentId: studentId,
        mcqScore: mcqScore,
        mcqTotal: mcqTotal,
      ),
    );
  }

  Stream<T> _mapFailures<T>(Stream<T> source) {
    return source
        // بنحوّل الـ stream لنوعه الصحيح وقت التشغيل (Model -> Entity)
        // وإلا الـ transform تحت بيفشل بـ TypeError
        .map<T>((event) => event)
        .transform(
          StreamTransformer<T, T>.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(_toFailure(error), stackTrace);
            },
          ),
        );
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