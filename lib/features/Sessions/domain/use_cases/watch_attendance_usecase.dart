import '../entities/attendance_entity.dart';
import '../repositories/attendance_repository.dart';

class WatchAttendanceUseCase {
  final AttendanceRepository repository;
  const WatchAttendanceUseCase(this.repository);

  Stream<List<AttendanceEntity>> call({
    required String classId,
    required String sessionId,
  }) =>
      repository.watchAttendance(classId: classId, sessionId: sessionId);
}