import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/errors/app_failure.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_class_students_usecase.dart';

import '../../domain/entities/attendance_entity.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/use_cases/end_session_usecase.dart';
import '../../domain/use_cases/watch_attendance_usecase.dart';
import '../../domain/use_cases/watch_session_usecase.dart';

enum LiveStatus { present, pending, absent }

class LiveRow {
  final StudentEntity student;
  final LiveStatus status;
  const LiveRow(this.student, this.status);
}

class LiveSessionProvider extends ChangeNotifier {
  final WatchSessionUseCase _watchSession;
  final WatchAttendanceUseCase _watchAttendance;
  final WatchClassStudentsUseCase _watchStudents;
  final EndSessionUseCase _endSession;

  LiveSessionProvider({
    required SessionEntity initial,
    required WatchSessionUseCase watchSession,
    required WatchAttendanceUseCase watchAttendance,
    required WatchClassStudentsUseCase watchStudents,
    required EndSessionUseCase endSession,
  })  : _session = initial,
        _watchSession = watchSession,
        _watchAttendance = watchAttendance,
        _watchStudents = watchStudents,
        _endSession = endSession {
    _listen();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  SessionEntity _session;
  List<StudentEntity> _students = [];
  Map<String, AttendanceEntity> _attendance = {};
  bool _isLoading = true;
  bool _ending = false;
  bool _autoEndTried = false;
  String? _error;

  StreamSubscription<SessionEntity?>? _sessionSub;
  StreamSubscription<List<AttendanceEntity>>? _attendanceSub;
  StreamSubscription<List<StudentEntity>>? _studentsSub;
  Timer? _ticker;

  SessionEntity get session => _session;
  bool get isLoading => _isLoading;
  bool get isEnding => _ending;
  String? get error => _error;
  bool get isClosed => _session.status == SessionStatus.closed;
  Duration get remaining => _session.remaining;

  List<LiveRow> get rows => _students.map((s) {
        final a = _attendance[s.uid];
        final status = a?.status == AttendanceStatus.present
            ? LiveStatus.present
            : (isClosed ? LiveStatus.absent : LiveStatus.pending);
        return LiveRow(s, status);
      }).toList();

  int get presentCount =>
      rows.where((r) => r.status == LiveStatus.present).length;
  int get totalCount => _students.length;

  void _listen() {
    final classId = _session.classId;
    final sessionId = _session.id;

    _sessionSub = _watchSession(classId: classId, sessionId: sessionId).listen(
      (s) {
        if (s != null) _session = s;
        notifyListeners();
      },
      onError: (_) {},
    );

    _attendanceSub =
        _watchAttendance(classId: classId, sessionId: sessionId).listen(
      (list) {
        _attendance = {for (final a in list) a.studentId: a};
        notifyListeners();
      },
      onError: (_) {},
    );

    _studentsSub = _watchStudents(classId).listen(
      (list) {
        _students = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _error = 'Could not load students';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void _tick() {
    // لما الوقت يخلص الجلسة بتتقفل أوتوماتيك (مرة واحدة)
    if (!isClosed && remaining == Duration.zero && !_autoEndTried) {
      _autoEndTried = true;
      end();
    }
    notifyListeners();
  }

  Future<void> end() async {
    if (_ending || isClosed) return;
    _ending = true;
    _error = null;
    notifyListeners();
    try {
      await _endSession(classId: _session.classId, sessionId: _session.id);
    } on AppFailure catch (f) {
      _error = f.message;
    } on AppException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Something went wrong. Please try again';
    } finally {
      _ending = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _sessionSub?.cancel();
    _attendanceSub?.cancel();
    _studentsSub?.cancel();
    super.dispose();
  }
}