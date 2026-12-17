import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nctu_app/core/errors/app_exception.dart';

import '../models/quiz_submission_model.dart';

class QuizResultsRemoteDataSource {
  final FirebaseFirestore _db;

  QuizResultsRemoteDataSource({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  Stream<List<QuizSubmissionModel>> watchSubmissions(
    String classId,
    String quizId,
  ) {
    final source = _db
        .collection('classes')
        .doc(classId)
        .collection('quizzes')
        .doc(quizId)
        .collection('submissions')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => QuizSubmissionModel.fromMap(d.data(), d.id))
              .toList(growable: false),
        );

    return source.transform(
      StreamTransformer<List<QuizSubmissionModel>, List<QuizSubmissionModel>>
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