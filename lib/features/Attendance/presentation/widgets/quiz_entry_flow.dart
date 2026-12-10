
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';
import 'package:nctu_app/features/QuiezMangament/data/data_sources/quiz_taking_remote_data_source.dart';
import 'package:nctu_app/features/QuiezMangament/data/repositories_impl/quiz_taking_repository_impl.dart';
import 'package:nctu_app/features/QuiezMangament/domain/entities/quiz_entity.dart';
import 'package:nctu_app/features/QuiezMangament/domain/use_cases/watch_student_quizzes_usecase.dart';
import 'package:nctu_app/features/QuiezMangament/presentation/pages/take_quiz_page.dart';

import 'quiz_alert_dialog.dart';

Future<void> enterQuizFlow(
  BuildContext context,
  SessionEntity session,
) async {
  final entered = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => QuizAlertDialog(session: session),
  );

  if (entered == true && context.mounted) {
    await openQuiz(context, session);
  }
}

Future<void> openQuiz(
  BuildContext context,
  SessionEntity session,
) async {
  if (session.quizId == null || session.quizId!.isEmpty) {
    _showError(context, 'Quiz ID not found');
    return;
  }

  try {
    final repo = QuizTakingRepositoryImpl(
      QuizTakingRemoteDataSource(),
    );

    final quizzesStream = WatchStudentQuizzesUseCase(repo)(
      session.classId,
    );

    final List<QuizEntity> quizzes = await quizzesStream
        .firstWhere(
          (list) => list.any((quiz) => quiz.id == session.quizId),
        )
        .timeout(const Duration(seconds: 15));

    final quiz = quizzes.firstWhere(
      (quiz) => quiz.id == session.quizId,
    );

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TakeQuizPage(
          quiz: quiz,
          className: session.className,
        ),
      ),
    );
  } catch (e) {
    if (!context.mounted) return;

    _showError(context, 'Could not load this quiz. Please try again.');
  }
}

void _showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message)),
    );
}
