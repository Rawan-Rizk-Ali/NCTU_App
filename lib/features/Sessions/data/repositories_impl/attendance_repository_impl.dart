import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/errors/app_failure.dart';

import '../../domain/entities/attendance_entity.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../data_sources/attendance_remote_data_source.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource remote;
  const AttendanceRepositoryImpl(this.remote);

  @override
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
  }) {
    return _guard(() => remote.startSession(
          classId: classId,
          className: className,
          teacherId: teacherId,
          mode: mode,
          latitude: latitude,
          longitude: longitude,
          radiusMeters: radiusMeters,
          durationSeconds: durationSeconds,
          quizId: quizId,
          quizTitle: quizTitle,
        ));
  }

  @override
  Stream<SessionEntity?> watchSession({
    required String classId,
    required String sessionId,
  }) =>
      remote.watchSession(classId, sessionId);

  @override
  Stream<List<AttendanceEntity>> watchAttendance({
    required String classId,
    required String sessionId,
  }) =>
      remote.watchAttendance(classId, sessionId);

  @override
  Future<void> endSession({
    required String classId,
    required String sessionId,
  }) {
    return _guard(() => remote.endSession(classId, sessionId));
  }

  @override
  Future<AttendanceEntity> punchIn({
    required SessionEntity session,
    required String studentId,
    required String studentName,
    required double latitude,
    required double longitude,
    required double distanceMeters,
    required AttendanceStatus status,
  }) {
    return _guard(() => remote.punchIn(
          session: session,
          studentId: studentId,
          studentName: studentName,
          latitude: latitude,
          longitude: longitude,
          distanceMeters: distanceMeters,
          status: status,
        ));
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message, code: e.code);
    } on PermissionException catch (e) {
      throw PermissionFailure(message: e.message, code: e.code);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, code: e.code);
    } on CacheException catch (e) {
      throw CacheFailure(message: e.message, code: e.code);
    } on AppException catch (e) {
      throw UnexpectedFailure(message: e.message, code: e.code);
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }

@override
Stream<List<SessionEntity>> watchTeacherSessions({
  required String teacherId,
}) =>
    remote.watchTeacherSessions(teacherId);
@override
Stream<SessionEntity?> watchActiveSession(String classId) =>
    remote.watchActiveSession(classId);

@override
Stream<AttendanceEntity?> watchMyAttendance({
  required String classId,
  required String sessionId,
  required String studentId,
}) =>
    remote.watchMyAttendance(classId, sessionId, studentId);
}