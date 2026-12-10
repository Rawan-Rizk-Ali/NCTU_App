import '../entities/attendance_entity.dart';
import '../entities/session_entity.dart';

abstract class AttendanceRepository {
  Future<SessionEntity> startSession({
    required String classId,
    required String className,
    required String teacherId,
    required SessionMode mode,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required int durationSeconds,
    String? quizId,
    String? quizTitle,
  });

  Stream<SessionEntity?> watchSession({
    required String classId,
    required String sessionId,
  });

  Stream<List<AttendanceEntity>> watchAttendance({
    required String classId,
    required String sessionId,
  });

  Future<void> endSession({
    required String classId,
    required String sessionId,
  });

  Future<AttendanceEntity> punchIn({
    required SessionEntity session,
    required String studentId,
    required String studentName,
    required double latitude,
    required double longitude,
    required double distanceMeters,
    required AttendanceStatus status,
  });

  Stream<List<SessionEntity>> watchTeacherSessions({
    required String teacherId,
  });

  Stream<SessionEntity?> watchActiveSession(String classId);

  Stream<AttendanceEntity?> watchMyAttendance({
    required String classId,
    required String sessionId,
    required String studentId,
  });
}