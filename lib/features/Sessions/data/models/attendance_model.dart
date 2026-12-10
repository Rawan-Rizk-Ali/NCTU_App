import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/attendance_entity.dart';

class AttendanceModel extends AttendanceEntity {
  const AttendanceModel({
    required super.studentId,
    required super.studentName,
    required super.status,
    required super.distanceMeters,
    required super.latitude,
    required super.longitude,
    required super.punchedAt,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map, String id) {
    return AttendanceModel(
      studentId: map['studentId'] ?? id,
      studentName: map['studentName'] ?? '',
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AttendanceStatus.rejected,
      ),
      distanceMeters: (map['distanceMeters'] ?? 0).toDouble(),
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      punchedAt: (map['punchedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'studentId': studentId,
        'studentName': studentName,
        'status': status.name,
        'distanceMeters': distanceMeters,
        'latitude': latitude,
        'longitude': longitude,
        'punchedAt': FieldValue.serverTimestamp(),
      };
}