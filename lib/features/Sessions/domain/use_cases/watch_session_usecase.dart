import '../entities/session_entity.dart';
import '../repositories/attendance_repository.dart';

class WatchSessionUseCase {
  final AttendanceRepository repository;
  const WatchSessionUseCase(this.repository);

  Stream<SessionEntity?> call({
    required String classId,
    required String sessionId,
  }) =>
      repository.watchSession(classId: classId, sessionId: sessionId);
}