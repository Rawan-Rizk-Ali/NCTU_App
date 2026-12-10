import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nctu_app/core/errors/app_exception.dart';

import '../../domain/entities/attendance_entity.dart';
import '../../domain/entities/session_entity.dart';
import '../models/attendance_model.dart';
import '../models/session_model.dart';

class AttendanceRemoteDataSource {
  final FirebaseFirestore _db;

  AttendanceRemoteDataSource({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _classRef(String classId) =>
      _db.collection('classes').doc(classId);

  CollectionReference<Map<String, dynamic>> _sessions(String classId) =>
      _classRef(classId).collection('sessions');

  Future<SessionModel> startSession({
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
  }) async {
    final ref = _sessions(classId).doc();
    final model = SessionModel(
      id: ref.id,
      classId: classId,
      className: className,
      teacherId: teacherId,
      mode: mode,
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
      durationSeconds: durationSeconds,
      startedAt: DateTime.now(),
      status: SessionStatus.active,
      quizId: quizId,
      quizTitle: quizTitle,
    );

    try {
      final batch = _db.batch();
      batch.set(ref, model.toMap());
      batch.update(_classRef(classId), {
        'sessionsCount': FieldValue.increment(1),
      });
      await batch.commit();
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
    return model;
  }

  Stream<SessionModel?> watchSession(String classId, String sessionId) {
    return _sessions(classId).doc(sessionId).snapshots().map((d) {
      final data = d.data();
      if (!d.exists || data == null) return null;
      return SessionModel.fromMap(data, d.id);
    });
  }

  Stream<List<AttendanceModel>> watchAttendance(
    String classId,
    String sessionId,
  ) {
    return _sessions(classId)
        .doc(sessionId)
        .collection('attendance')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AttendanceModel.fromMap(d.data(), d.id))
            .toList());
  }

Future<void> endSession(String classId, String sessionId) async {
  try {
    await _sessions(classId).doc(sessionId).update({
      'status': SessionStatus.closed.name,
      'endedAt': FieldValue.serverTimestamp(),
    });
  } on FirebaseException catch (e) {
    throw _mapError(e);
  }
}


  Future<AttendanceModel> punchIn({
    required SessionEntity session,
    required String studentId,
    required String studentName,
    required double latitude,
    required double longitude,
    required double distanceMeters,
    required AttendanceStatus status,
  }) async {
    final model = AttendanceModel(
      studentId: studentId,
      studentName: studentName,
      status: status,
      distanceMeters: distanceMeters,
      latitude: latitude,
      longitude: longitude,
      punchedAt: DateTime.now(),
    );

    try {
      // اسم الـ document = studentId ← مفيش تسجيل مرتين
      await _sessions(session.classId)
          .doc(session.id)
          .collection('attendance')
          .doc(studentId)
          .set(model.toMap());
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
    return model;
  }

  AppException _mapError(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
        return NetworkException(code: e.code);
      case 'permission-denied':
        return PermissionException(code: e.code);
      default:
        return ServerException(
            message: e.message ?? 'Server operation failed', code: e.code);
    }
  }

Stream<List<SessionModel>> watchTeacherSessions(String teacherId) {
  return _db
      .collectionGroup('sessions')
      .where('teacherId', isEqualTo: teacherId)
      .orderBy('startedAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => SessionModel.fromMap(doc.data(), doc.id))
            .toList(),
      );
}
/// آخر جلسة حالتها active في الكلاس (الفلترة بالوقت بتتم في الـ Provider)
Stream<SessionModel?> watchActiveSession(String classId) {
  return _sessions(classId)
      .where('status', isEqualTo: SessionStatus.active.name)
      .snapshots()
      .map((snap) {
    final list = snap.docs
        .map((d) => SessionModel.fromMap(d.data(), d.id))
        .toList();
    if (list.isEmpty) return null;
    list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return list.first;
  });
}

Stream<AttendanceModel?> watchMyAttendance(
  String classId,
  String sessionId,
  String studentId,
) {
  return _sessions(classId)
      .doc(sessionId)
      .collection('attendance')
      .doc(studentId)
      .snapshots()
      .map((d) {
    final data = d.data();
    if (!d.exists || data == null) return null;
    return AttendanceModel.fromMap(data, d.id);
  });
}

}