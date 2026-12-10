import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:nctu_app/features/Attendance/presentation/widgets/watch_active_session_usecase.dart';
import 'package:nctu_app/features/Attendance/presentation/widgets/watch_my_attendance_usecase.dart';
import 'package:nctu_app/features/Sessions/domain/entities/attendance_entity.dart';
import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';

class StudentAttendanceProvider extends ChangeNotifier {
  final String classId;
  final String studentId;
  final WatchActiveSessionUseCase _watchActive;
  final WatchMyAttendanceUseCase _watchMine;
  final FirebaseFirestore _firestore;

  StudentAttendanceProvider({
    required this.classId,
    required this.studentId,
    required WatchActiveSessionUseCase watchActive,
    required WatchMyAttendanceUseCase watchMine,
    FirebaseFirestore? firestore,
  })  : _watchActive = watchActive,
        _watchMine = watchMine,
        _firestore = firestore ?? FirebaseFirestore.instance {
    _listen();
    _listenSessions();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_session != null) notifyListeners();
    });
  }

  StreamSubscription<SessionEntity?>? _sessionSub;
  StreamSubscription<AttendanceEntity?>? _attendanceSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _allSessionsSub;
  Timer? _ticker;

  SessionEntity? _session;
  AttendanceEntity? _mine;
  bool _mineLoaded = false;

  final Set<String> _sessionIds = {};
  final Map<String, AttendanceEntity?> _myAttendanceBySession = {};
  final Map<String, StreamSubscription<AttendanceEntity?>> _perSessionSubs =
      {};

  SessionEntity? get activeSession {
    final s = _session;
    return (s != null && s.isActive) ? s : null;
  }

  bool get hasActiveSession => activeSession != null;
  bool get isPresent => _mine?.status == AttendanceStatus.present;
  bool get wasRejected => _mine?.status == AttendanceStatus.rejected;
  AttendanceEntity? get myAttendance => _mine;
  bool get attendanceChecked => _mineLoaded;

  int get attendedCount => _myAttendanceBySession.values
      .where((a) => a?.status == AttendanceStatus.present)
      .length;

  int get totalSessions {
    final activeId = activeSession?.id;

    if (activeId == null || !_sessionIds.contains(activeId)) {
      return _sessionIds.length;
    }

    final presentInActive =
        _myAttendanceBySession[activeId]?.status == AttendanceStatus.present;

    return presentInActive ? _sessionIds.length : _sessionIds.length - 1;
  }

  void _listen() {
    _sessionSub = _watchActive(classId).listen((s) {
      final changed = s?.id != _session?.id;
      _session = s;

      if (changed) {
        _mine = null;
        _mineLoaded = false;
        _attendanceSub?.cancel();
        if (s != null) {
          _attendanceSub = _watchMine(
            classId: classId,
            sessionId: s.id,
            studentId: studentId,
          ).listen((a) {
            _mine = a;
            _mineLoaded = true;
            notifyListeners();
          }, onError: (_) {});
        }
      }
      notifyListeners();
    }, onError: (_) {});
  }

  void _listenSessions() {
    _allSessionsSub = _firestore
        .collection('classes')
        .doc(classId)
        .collection('sessions')
        .snapshots()
        .listen((snapshot) {
      final ids = snapshot.docs.map((d) => d.id).toSet();

      for (final removed in _sessionIds.difference(ids).toList()) {
        _perSessionSubs.remove(removed)?.cancel();
        _myAttendanceBySession.remove(removed);
      }

      for (final added in ids.difference(_sessionIds)) {
        _perSessionSubs[added] = _watchMine(
          classId: classId,
          sessionId: added,
          studentId: studentId,
        ).listen((a) {
          _myAttendanceBySession[added] = a;
          notifyListeners();
        }, onError: (_) {});
      }

      _sessionIds
        ..clear()
        ..addAll(ids);

      notifyListeners();
    }, onError: (e) => debugPrint('CLASS SESSIONS ERROR: $e'));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _sessionSub?.cancel();
    _attendanceSub?.cancel();
    _allSessionsSub?.cancel();

    for (final sub in _perSessionSubs.values) {
      sub.cancel();
    }

    super.dispose();
  }
}