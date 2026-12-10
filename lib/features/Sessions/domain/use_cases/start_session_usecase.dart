import 'package:nctu_app/core/errors/app_failure.dart';
import 'package:nctu_app/core/services/location_service.dart';

import '../entities/session_entity.dart';
import '../repositories/attendance_repository.dart';

class StartSessionUseCase {
  final AttendanceRepository repository;
  final LocationService location;
  const StartSessionUseCase(this.repository, this.location);

  Future<SessionEntity> call({
    required String classId,
    required String className,
    required String teacherId,
    required SessionMode mode,
    required int radiusMeters,
    required int durationSeconds,
    String? quizId,
    String? quizTitle,
  }) async {
    final isQuiz = mode == SessionMode.quiz;

    if (isQuiz && (quizId == null || quizId.isEmpty)) {
      throw const ValidationFailure(message: 'Choose the quiz for this session');
    }

    final position = await location.getCurrentPosition();

    return repository.startSession(
      classId: classId,
      className: className,
      teacherId: teacherId,
      mode: mode,
      latitude: position.latitude,
      longitude: position.longitude,
      radiusMeters: radiusMeters,
      durationSeconds: durationSeconds,
      quizId: isQuiz ? quizId : null,
      quizTitle: isQuiz ? quizTitle : null,
    );
  }
}