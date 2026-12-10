
import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';
import 'package:nctu_app/features/Sessions/domain/repositories/attendance_repository.dart';

class WatchActiveSessionUseCase {
  final AttendanceRepository repository;
  const WatchActiveSessionUseCase(this.repository);

  Stream<SessionEntity?> call(String classId) =>
      repository.watchActiveSession(classId);
}