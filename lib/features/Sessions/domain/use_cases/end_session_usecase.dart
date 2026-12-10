import '../repositories/attendance_repository.dart';

class EndSessionUseCase {
  final AttendanceRepository repository;
  const EndSessionUseCase(this.repository);

  Future<void> call({required String classId, required String sessionId}) =>
      repository.endSession(classId: classId, sessionId: sessionId);
}