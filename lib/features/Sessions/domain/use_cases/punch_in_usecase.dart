import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/services/location_service.dart';

import '../entities/attendance_entity.dart';
import '../entities/session_entity.dart';
import '../repositories/attendance_repository.dart';

class PunchInUseCase {
  final AttendanceRepository repository;
  final LocationService location;
  const PunchInUseCase(this.repository, this.location);

  /// لو الـ GPS دقته أسوأ من كده بنطلب من الطالب يحاول تاني
  static const double maxAccuracyMeters = 50;

  Future<AttendanceEntity> call({
    required SessionEntity session,
    required String studentId,
    required String studentName,
  }) async {
    if (!session.isActive) {
      throw const ServerException(
        message: 'This session has ended.',
        code: 'session-closed',
      );
    }

    final position = await location.getCurrentPosition();

    if (position.accuracy > maxAccuracyMeters) {
      throw const ServerException(
        message: 'GPS signal is weak. Move to an open area and try again.',
        code: 'low-accuracy',
      );
    }

    final distance = location.distanceInMeters(
      fromLatitude: position.latitude,
      fromLongitude: position.longitude,
      toLatitude: session.latitude,
      toLongitude: session.longitude,
    );

    return repository.punchIn(
      session: session,
      studentId: studentId,
      studentName: studentName,
      latitude: position.latitude,
      longitude: position.longitude,
      distanceMeters: distance,
      status: distance <= session.radiusMeters
          ? AttendanceStatus.present
          : AttendanceStatus.rejected,
    );
  }
}