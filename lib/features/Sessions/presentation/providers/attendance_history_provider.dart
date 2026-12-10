import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_class_students_usecase.dart';
import 'package:nctu_app/features/Sessions/domain/entities/attendance_entity.dart';
import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';
import 'package:nctu_app/features/Sessions/domain/use_cases/watch_attendance_usecase.dart';
import 'package:nctu_app/features/Sessions/domain/use_cases/watch_teacher_sessions_usecase.dart';

enum StudentAttendanceState {
  present,
  absent,
  rejected,
  notCheckedIn,
}

class StudentAttendanceRecord {
  final StudentEntity student;
  final AttendanceEntity? attendance;
  final StudentAttendanceState state;

  const StudentAttendanceRecord({
    required this.student,
    required this.attendance,
    required this.state,
  });
}

class SessionAttendanceSummary {
  final List<StudentAttendanceRecord> records;

  const SessionAttendanceSummary({required this.records});

  int get total => records.length;

  int get present =>
      records.where((r) => r.state == StudentAttendanceState.present).length;

  int get absent =>
      records.where((r) => r.state == StudentAttendanceState.absent).length;

  int get rejected =>
      records.where((r) => r.state == StudentAttendanceState.rejected).length;

  int get notCheckedIn => records
      .where((r) => r.state == StudentAttendanceState.notCheckedIn)
      .length;
}

/// Class option shown in the class picker
class HistoryClassOption {
  final String id;
  final String name;

  const HistoryClassOption({required this.id, required this.name});
}

class AttendanceHistoryProvider extends ChangeNotifier {
  final WatchTeacherSessionsUseCase _watchSessions;
  final WatchAttendanceUseCase _watchAttendance;
  final WatchClassStudentsUseCase _watchStudents;

  AttendanceHistoryProvider(
    this._watchSessions,
    this._watchAttendance,
    this._watchStudents,
  );

  List<SessionEntity> _sessions = [];

  bool _isLoading = true;
  String? _error;

  String? _selectedClassId;
  DateTime _selectedDate = _dateOnly(DateTime.now());

  StreamSubscription<List<SessionEntity>>? _subscription;

  final Map<String, List<AttendanceEntity>> _attendanceBySession = {};
  final Map<String, List<StudentEntity>> _studentsBySession = {};

  final Set<String> _attendanceLoaded = {};
  final Set<String> _studentsLoaded = {};
  final Set<String> _detailsStarted = {};
  final Set<String> _loadingDetails = {};

  final Map<String, String> _detailsErrors = {};

  final Map<String, StreamSubscription<List<AttendanceEntity>>>
      _attendanceSubscriptions = {};

  final Map<String, StreamSubscription<List<StudentEntity>>>
      _studentsSubscriptions = {};

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  // ───────────── Getters ─────────────

  DateTime get selectedDate => _selectedDate;
  String? get selectedClassId => _selectedClassId;

  bool get isLoading => _isLoading;
  String? get error => _error;

  List<SessionEntity> get sessions => _sessions;
  int get allSessionsCount => _sessions.length;

  /// Unique classes found in the teacher's sessions (latest first)
  List<HistoryClassOption> get classes {
    final map = <String, String>{};
    for (final s in _sessions) {
      map.putIfAbsent(s.classId, () => s.className);
    }
    return map.entries
        .map((e) => HistoryClassOption(id: e.key, name: e.value))
        .toList();
  }

  /// Sessions of the selected class only
  List<SessionEntity> get _classSessions {
    if (_selectedClassId == null) return const [];
    return _sessions.where((s) => s.classId == _selectedClassId).toList();
  }

  /// Days (date only) that have sessions for the selected class
  /// -> used for the small dots in the calendar
  Set<DateTime> get daysWithSessions =>
      _classSessions.map((s) => _dateOnly(s.startedAt)).toSet();

  /// Sessions of the selected class on the selected date
  List<SessionEntity> get filteredSessions {
    return _classSessions.where((s) {
      return s.startedAt.year == _selectedDate.year &&
          s.startedAt.month == _selectedDate.month &&
          s.startedAt.day == _selectedDate.day;
    }).toList();
  }

  int get totalSessions => filteredSessions.length;

  int get closedSessions =>
      filteredSessions.where((s) => s.status == SessionStatus.closed).length;

  int get activeSessions => filteredSessions.where((s) => s.isActive).length;

  // ───────────── Selection ─────────────

  /// Choose a class, then jump to its latest session day
  void selectClass(String classId) {
    _selectedClassId = classId;

    final classSessions = _classSessions; // already sorted, newest first
    if (classSessions.isNotEmpty) {
      _selectedDate = _dateOnly(classSessions.first.startedAt);
    }

    notifyListeners();
  }

  void selectDate(DateTime date) {
    _selectedDate = _dateOnly(date);
    notifyListeners();
  }

  // ───────────── Attendance details ─────────────

  String _sessionKey(SessionEntity session) {
    return '${session.classId}_${session.id}';
  }

  void loadSessionDetails(SessionEntity session) {
    final key = _sessionKey(session);

    if (_detailsStarted.contains(key) && !_detailsErrors.containsKey(key)) {
      return;
    }

    _attendanceSubscriptions[key]?.cancel();
    _studentsSubscriptions[key]?.cancel();

    _detailsStarted.add(key);
    _loadingDetails.add(key);
    _detailsErrors.remove(key);

    _attendanceLoaded.remove(key);
    _studentsLoaded.remove(key);

    notifyListeners();

    _attendanceSubscriptions[key] = _watchAttendance(
      classId: session.classId,
      sessionId: session.id,
    ).listen(
      (attendance) {
        _attendanceBySession[key] = attendance;
        _attendanceLoaded.add(key);
        _updateDetailsLoading(key);
      },
      onError: (error) => _handleDetailsError(key, error),
    );

    _studentsSubscriptions[key] = _watchStudents(session.classId).listen(
      (students) {
        _studentsBySession[key] = students;
        _studentsLoaded.add(key);
        _updateDetailsLoading(key);
      },
      onError: (error) => _handleDetailsError(key, error),
    );
  }

  void _updateDetailsLoading(String key) {
    if (_attendanceLoaded.contains(key) && _studentsLoaded.contains(key)) {
      _loadingDetails.remove(key);
    }
    notifyListeners();
  }

  void _handleDetailsError(String key, Object error) {
    debugPrint('SESSION ATTENDANCE ERROR: $error');

    _detailsErrors[key] = 'Could not load student attendance.';
    _loadingDetails.remove(key);

    notifyListeners();
  }

  bool isLoadingDetails(SessionEntity session) {
    return _loadingDetails.contains(_sessionKey(session));
  }

  String? detailsError(SessionEntity session) {
    return _detailsErrors[_sessionKey(session)];
  }

  SessionAttendanceSummary? summaryFor(SessionEntity session) {
    final key = _sessionKey(session);

    if (!_attendanceLoaded.contains(key) || !_studentsLoaded.contains(key)) {
      return null;
    }

    final students = _studentsBySession[key] ?? [];
    final attendance = _attendanceBySession[key] ?? [];

    final attendanceMap = {
      for (final item in attendance) item.studentId: item,
    };

    final sessionFinished =
        session.status == SessionStatus.closed || !session.isActive;

    final records = students.map((student) {
      final attendanceRecord = attendanceMap[student.uid];

      StudentAttendanceState state;

      if (attendanceRecord != null) {
        state = attendanceRecord.status == AttendanceStatus.present
            ? StudentAttendanceState.present
            : StudentAttendanceState.rejected;
      } else {
        state = sessionFinished
            ? StudentAttendanceState.absent
            : StudentAttendanceState.notCheckedIn;
      }

      return StudentAttendanceRecord(
        student: student,
        attendance: attendanceRecord,
        state: state,
      );
    }).toList()
      // Sort by name so the grid order stays stable
      ..sort((a, b) => a.student.fullName
          .toLowerCase()
          .compareTo(b.student.fullName.toLowerCase()));

    return SessionAttendanceSummary(records: records);
  }

  // ───────────── Load teacher sessions ─────────────

  void loadSessions(String teacherId) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription?.cancel();

    _subscription = _watchSessions(teacherId: teacherId).listen(
      (sessions) {
        _sessions = List<SessionEntity>.from(sessions)
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('ATTENDANCE HISTORY ERROR: $error');

        _error = 'Could not load attendance history';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();

    for (final s in _attendanceSubscriptions.values) {
      s.cancel();
    }
    for (final s in _studentsSubscriptions.values) {
      s.cancel();
    }

    super.dispose();
  }
}