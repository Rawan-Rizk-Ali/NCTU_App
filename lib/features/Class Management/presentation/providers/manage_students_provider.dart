import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_failure.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';

import '../../domain/use_cases/remove_students_usecase.dart';
import '../../domain/use_cases/watch_class_students_usecase.dart';

class ManageStudentsProvider extends ChangeNotifier {
  final String classId;
  final WatchClassStudentsUseCase _watchStudents;
  final RemoveStudentsUseCase _removeStudents;

  ManageStudentsProvider({
    required this.classId,
    required WatchClassStudentsUseCase watchStudents,
    required RemoveStudentsUseCase removeStudents,
  })  : _watchStudents = watchStudents,
        _removeStudents = removeStudents {
    _listen();
  }

  StreamSubscription<List<StudentEntity>>? _sub;

  List<StudentEntity> _students = [];
  String _query = '';
  bool _isLoading = true;
  String? _removingId;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalCount => _students.length;
  bool isRemoving(String uid) => _removingId == uid;

  List<StudentEntity> get filtered {
    final q = _query.toLowerCase();
    if (q.isEmpty) return _students;
    return _students
        .where((s) =>
            s.fullName.toLowerCase().contains(q) ||
            s.universityId.toLowerCase().contains(q))
        .toList();
  }

  void _listen() {
    _isLoading = true;
    _error = null;
    _sub?.cancel();
    _sub = _watchStudents(classId).listen(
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

  void retry() {
    notifyListeners();
    _listen();
  }

  void setQuery(String value) {
    _query = value.trim();
    notifyListeners();
  }

  Future<bool> removeStudent(String uid) async {
    _removingId = uid;
    _error = null;
    notifyListeners();
    try {
      await _removeStudents(classId: classId, studentIds: [uid]);
      return true;
    } on AppFailure catch (f) {
      _error = f.message;
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again';
      return false;
    } finally {
      _removingId = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}