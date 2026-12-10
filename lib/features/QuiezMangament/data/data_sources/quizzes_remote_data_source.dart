import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nctu_app/core/errors/app_exception.dart';

import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_question_entity.dart';
import '../models/quiz_model.dart';
import '../models/quiz_question_model.dart';

class QuizzesRemoteDataSource {
  static const Duration _writeTimeout = Duration(seconds: 15);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  QuizzesRemoteDataSource({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _quizzes(String classId) =>
      _db.collection('classes').doc(classId).collection('quizzes');

  Future<String> createQuiz({
    required String classId,
    required String title,
    required int durationMinutes,
    required List<QuizQuestionEntity> questions,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const PermissionException(message: 'You are not signed in.');
    }

    final models = <QuizQuestionModel>[
      for (var i = 0; i < questions.length; i++)
        QuizQuestionModel.fromEntity(questions[i], i),
    ];

    final quizRef = _quizzes(classId).doc();
    final batch = _db.batch();

    // الكويز نفسه: الأسئلة من غير الإجابات الصح
    batch.set(quizRef, {
      'title': title.trim(),
      'durationMinutes': durationMinutes,
      'status': 'active',
      'teacherId': uid,
      'questions': models.map((q) => q.toPublicMap()).toList(growable: false),
      'questionCount': models.length,
      'totalPoints': models.fold<int>(0, (sum, q) => sum + q.points),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // مفتاح الإجابات في document منفصل
    // مفتاح الإجابات في document منفصل (MCQ: رقم الإجابة، المقالي: إجابة نموذجية)
    batch.set(quizRef.collection('private').doc('answerKey'), {
      'answers': {
        for (final q in models.where((q) => q.isMcq)) q.id: q.correctIndex,
      },
      'modelAnswers': {
        for (final q in models.where((q) => !q.isMcq))
          q.id: q.modelAnswer ?? '',
      },
    });

    await _run(() => batch.commit());
    return quizRef.id;
  }

  Stream<List<QuizModel>> watchClassQuizzes(String classId) {
    final source = _quizzes(classId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => QuizModel.fromMap(doc.id, classId, doc.data()))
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

  Future<void> setQuizStatus({
    required String classId,
    required String quizId,
    required QuizStatus status,
  }) {
    return _run(
      () => _quizzes(classId).doc(quizId).update({
        'status': status == QuizStatus.closed ? 'closed' : 'active',
      }),
    );
  }

  Future<void> deleteQuiz({
    required String classId,
    required String quizId,
  }) {
    final quizRef = _quizzes(classId).doc(quizId);
    final batch = _db.batch()
      ..delete(quizRef.collection('private').doc('answerKey'))
      ..delete(quizRef);

    return _run(() => batch.commit());
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(_writeTimeout);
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