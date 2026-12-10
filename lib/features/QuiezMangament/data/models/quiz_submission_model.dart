import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/quiz_submission_entity.dart';

class QuizSubmissionModel extends QuizSubmissionEntity {
  const QuizSubmissionModel({
    required super.quizId,
    required super.studentId,
    required super.studentName,
    required super.answers,
    required super.mcqScore,
    required super.mcqTotal,
    required super.totalPoints,
    required super.writtenCount,
    required super.graded,
    required super.submittedAt,
  });

  factory QuizSubmissionModel.fromMap(Map<String, dynamic> map, String id) {
    final rawAnswers = (map['answers'] as Map?) ?? const {};

    return QuizSubmissionModel(
      quizId: map['quizId'] as String? ?? '',
      studentId: map['studentId'] as String? ?? id,
      studentName: map['studentName'] as String? ?? '',
      answers: {
        for (final e in rawAnswers.entries)
          if (e.value != null) e.key.toString(): e.value as Object,
      },
      mcqScore: (map['mcqScore'] as num?)?.toInt() ?? 0,
      mcqTotal: (map['mcqTotal'] as num?)?.toInt() ?? 0,
      totalPoints: (map['totalPoints'] as num?)?.toInt() ?? 0,
      writtenCount: (map['writtenCount'] as num?)?.toInt() ?? 0,
      graded: map['graded'] as bool? ?? false,
      submittedAt:
          (map['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}