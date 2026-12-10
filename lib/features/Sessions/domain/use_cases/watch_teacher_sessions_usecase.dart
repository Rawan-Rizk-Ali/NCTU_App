
import '../entities/session_entity.dart';
import '../repositories/attendance_repository.dart';

class WatchTeacherSessionsUseCase {
  final AttendanceRepository repository;

  const WatchTeacherSessionsUseCase(this.repository);

  Stream<List<SessionEntity>> call({
    required String teacherId,
  }) {
    return repository.watchTeacherSessions(
      teacherId: teacherId,
    );
  }
}
