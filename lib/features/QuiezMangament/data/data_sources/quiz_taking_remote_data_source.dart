import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nctu_app/core/errors/app_exception.dart';

import '../../domain/entities/quiz_entity.dart';
import '../models/quiz_model.dart';
import '../models/quiz_submission_model.dart';

class QuizTakingRemoteDataSource {
  static const Duration _timeout = Duration(seconds: 15);

  final FirebaseFirestore _db;

  QuizTakingRemoteDataSource({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _quizzes(String classId) =>
      _db.collection('classes').doc(classId).collection('quizzes');

  DocumentReference<Map<String, dynamic>> _submissionRef(
    String classId,
    String quizId,
    String studentId,
  ) =>
      _quizzes(classId)
          .doc(quizId)
          .collection('submissions')
          .doc(studentId);

  Stream<List<QuizModel>> watchQuizzes(String classId) {
    final source = _quizzes(classId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => QuizModel.fromMap(d.id, classId, d.data()))
              .toList(growable: false),
        );

    return source.transform(
      StreamTransformer<List<QuizModel>, List<QuizModel>>.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(
            error is FirebaseException ? _mapError(error) : error,
            stackTrace,
          );
        },
      ),
    );
  }

  Stream<QuizSubmissionModel?> watchMySubmission(
    String classId,
    String quizId,
    String studentId,
  ) {
    final source =
        _submissionRef(classId, quizId, studentId).snapshots().map((d) {
      final data = d.data();
      if (!d.exists || data == null) return null;
      return QuizSubmissionModel.fromMap(data, d.id);
    });

    return source.transform(
      StreamTransformer<QuizSubmissionModel?, QuizSubmissionModel?>
          .fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(
            error is FirebaseException ? _mapError(error) : error,
            stackTrace,
          );
        },
      ),
    );
  }

  Future<void> submitAnswers({
    required QuizEntity quiz,
    required String studentId,
    required String studentName,
    required Map<String, Object> answers,
    required int writtenCount,
  }) {
    return _run(
      () => _submissionRef(quiz.classId, quiz.id, studentId).set({
        'quizId': quiz.id,
        'classId': quiz.classId,
        'studentId': studentId,
        'studentName': studentName,
        'answers': answers,
        'mcqScore': 0,
        'mcqTotal': 0,
        'writtenCount': writtenCount,
        'totalPoints': quiz.totalPoints,
        'graded': false,
        'submittedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  Future<Map<String, int>> getAnswerKey(String classId, String quizId) async {
    final snap = await _run(
      () => _quizzes(classId)
          .doc(quizId)
          .collection('private')
          .doc('answerKey')
          .get(),
    );

    final raw = (snap.data()?['answers'] as Map?) ?? const {};
    return {
      for (final e in raw.entries)
        if (e.value is num) e.key.toString(): (e.value as num).toInt(),
    };
  }

  Future<void> saveScore({
    required String classId,
    required String quizId,
    required String studentId,
    required int mcqScore,
    required int mcqTotal,
  }) {
    return _run(
      () => _submissionRef(classId, quizId, studentId).update({
        'mcqScore': mcqScore,
        'mcqTotal': mcqTotal,
        'graded': true,
      }),
    );
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(_timeout);
    } on TimeoutException {
      throw const NetworkException(
        message: 'The request took too long. Check your connection.',
        code: 'timeout',
      );
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
        return NetworkException(code: e.code);
      case 'permission-denied':
        return PermissionException(code: e.code);
      default:
        return ServerException(
          message: e.message ?? 'Server operation failed',
          code: e.code,
        );
    }
  }
}