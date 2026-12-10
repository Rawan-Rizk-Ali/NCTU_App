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
  Stream<List<QuizEntity>> watchQuizzes(String classId) =>
      remote.watchQuizzes(classId);

  @override
  Stream<QuizSubmissionEntity?> watchMySubmission({
    required String classId,
    required String quizId,
    required String studentId,
  }) =>
      remote.watchMySubmission(classId, quizId, studentId);

  @override
  Future<void> submitAnswers({
    required QuizEntity quiz,
    required String studentId,
    required String studentName,
    required Map<String, Object> answers,
    required int writtenCount,
  }) {
    return _guard(() => remote.submitAnswers(
          quiz: quiz,
          studentId: studentId,
          studentName: studentName,
          answers: answers,
          writtenCount: writtenCount,
        ));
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
    return _guard(() => remote.saveScore(
          classId: classId,
          quizId: quizId,
          studentId: studentId,
          mcqScore: mcqScore,
          mcqTotal: mcqTotal,
        ));
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message, code: e.code);
    } on PermissionException catch (e) {
      throw PermissionFailure(message: e.message, code: e.code);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, code: e.code);
    } on CacheException catch (e) {
      throw CacheFailure(message: e.message, code: e.code);
    } on AppException catch (e) {
      throw UnexpectedFailure(message: e.message, code: e.code);
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }
}