

import 'package:nctu_app/features/Sessions/domain/entities/attendance_entity.dart';
import 'package:nctu_app/features/Sessions/domain/repositories/attendance_repository.dart';

class WatchMyAttendanceUseCase {
  final AttendanceRepository repository;
  const WatchMyAttendanceUseCase(this.repository);

  Stream<AttendanceEntity?> call({
    required String classId,
    required String sessionId,
    required String studentId,
  }) =>
      repository.watchMyAttendance(
        classId: classId,
        sessionId: sessionId,
        studentId: studentId,
      );
}