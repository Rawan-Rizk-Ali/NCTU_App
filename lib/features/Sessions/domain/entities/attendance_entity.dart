enum AttendanceStatus { present, rejected }

class AttendanceEntity {
  final String studentId;
  final String studentName;
  final AttendanceStatus status;
  final double distanceMeters;
  final double latitude;
  final double longitude;
  final DateTime punchedAt;

  const AttendanceEntity({
    required this.studentId,
    required this.studentName,
    required this.status,
    required this.distanceMeters,
    required this.latitude,
    required this.longitude,
    required this.punchedAt,
  });
}