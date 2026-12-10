enum SessionMode { punchIn, quiz }

enum SessionStatus { active, closed }

class SessionEntity {
  final String id;
  final String classId;
  final String className;
  final String teacherId;
  final SessionMode mode;
  final double latitude;
  final double longitude;
  final int radiusMeters;
  final int durationSeconds;
  final DateTime startedAt;
  final DateTime? endedAt;
  final SessionStatus status;

  /// بيتملوا بس في جلسات الكويز
  final String? quizId;
  final String? quizTitle;

  const SessionEntity({
    required this.id,
    required this.classId,
    required this.className,
    required this.teacherId,
    required this.mode,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.durationSeconds,
    required this.startedAt,
    this.endedAt,
    required this.status,
    this.quizId,
    this.quizTitle,
  });

  DateTime get endsAt => startedAt.add(Duration(seconds: durationSeconds));

  Duration get remaining {
    final r = endsAt.difference(DateTime.now());
    return r.isNegative ? Duration.zero : r;
  }

  bool get isActive =>
      status == SessionStatus.active && remaining > Duration.zero;

  bool get isQuizSession =>
      mode == SessionMode.quiz && (quizId?.isNotEmpty ?? false);

  String get modeLabel => mode == SessionMode.quiz ? 'Quiz' : 'Punch-In';
}