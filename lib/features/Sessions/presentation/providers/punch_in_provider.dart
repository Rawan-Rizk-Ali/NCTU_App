import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_exception.dart';
import 'package:nctu_app/core/errors/app_failure.dart';

import '../../domain/entities/attendance_entity.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/use_cases/punch_in_usecase.dart';

enum PunchState { idle, loading, present, rejected }

class PunchInProvider extends ChangeNotifier {
  final SessionEntity session;
  final PunchInUseCase _punchIn;

  PunchInProvider({required this.session, required PunchInUseCase punchIn})
      : _punchIn = punchIn {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
    });
  }

  Timer? _ticker;
  PunchState _state = PunchState.idle;
  AttendanceEntity? _result;
  String? _error;

  PunchState get state => _state;
  AttendanceEntity? get result => _result;
  String? get error => _error;
  Duration get remaining => session.remaining;
  bool get canPunch => session.isActive && _state != PunchState.loading;

  Future<void> punch({
    required String studentId,
    required String studentName,
  }) async {
    if (!canPunch) return;
    _state = PunchState.loading;
    _error = null;
    notifyListeners();

    try {
      final att = await _punchIn(
        session: session,
        studentId: studentId,
        studentName: studentName,
      );
      _result = att;
      _state = att.status == AttendanceStatus.present
          ? PunchState.present
          : PunchState.rejected;
    } on AppFailure catch (f) {
      _error = f.message;
      _state = PunchState.idle;
    } on AppException catch (e) {
      _error = e.message;
      _state = PunchState.idle;
    } catch (_) {
      _error = 'Something went wrong. Please try again';
      _state = PunchState.idle;
    }
    notifyListeners();
  }

  void reset() {
    _state = PunchState.idle;
    _result = null;
    _error = null;
    notifyListeners();
  }


bool _disposed = false;

@override
void dispose() {
  _disposed = true;
  _ticker?.cancel();
  super.dispose();
}

@override
void notifyListeners() {
  if (_disposed) return;
  super.notifyListeners();
}

  
}