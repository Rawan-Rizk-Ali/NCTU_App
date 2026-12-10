import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/session_entity.dart';

class SessionModel extends SessionEntity {
  const SessionModel({
    required super.id,
    required super.classId,
    required super.className,
    required super.teacherId,
    required super.mode,
    required super.latitude,
    required super.longitude,
    required super.radiusMeters,
    required super.durationSeconds,
    required super.startedAt,
    super.endedAt,
    required super.status,
    super.quizId,
    super.quizTitle,
  });

  factory SessionModel.fromMap(Map<String, dynamic> map, String id) {
    return SessionModel(
      id: id,
      classId: map['classId'] ?? '',
      className: map['className'] ?? '',
      teacherId: map['teacherId'] ?? '',
      mode: SessionMode.values.firstWhere(
        (e) => e.name == map['mode'],
        orElse: () => SessionMode.punchIn,
      ),
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      radiusMeters: (map['radiusMeters'] ?? 50).toInt(),
      durationSeconds: (map['durationSeconds'] ?? 120).toInt(),
      startedAt: (map['startedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endedAt: (map['endedAt'] as Timestamp?)?.toDate(),
      status: SessionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => SessionStatus.active,
      ),
      quizId: map['quizId'] as String?,
      quizTitle: map['quizTitle'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'classId': classId,
        'className': className,
        'teacherId': teacherId,
        'mode': mode.name,
        'latitude': latitude,
        'longitude': longitude,
        'radiusMeters': radiusMeters,
        'durationSeconds': durationSeconds,
        'startedAt': FieldValue.serverTimestamp(),
        'status': status.name,
        if (quizId != null) 'quizId': quizId,
        if (quizTitle != null) 'quizTitle': quizTitle,
      };
}