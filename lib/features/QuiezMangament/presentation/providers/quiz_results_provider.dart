import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_failure.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_class_students_usecase.dart';

import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_submission_entity.dart';
import '../../domain/use_cases/watch_quiz_submissions_usecase.dart';

enum ResultFilter { all, submitted, missing }

enum ResultSort { highest, lowest, name }

class ResultRow {
  final StudentEntity student;
  final QuizSubmissionEntity? submission;

  const ResultRow(this.student, this.submission);

  bool get submitted => submission != null;

  /// نسبة درجة الـ MCQ (null لو لسه ماتصححش أو مفيش MCQ)
  double? get percent {
    final s = submission;
    if (s == null || !s.graded || s.mcqTotal <= 0) return null;
    return s.mcqScore / s.mcqTotal;
  }
}

class QuizResultsProvider extends ChangeNotifier {
  final QuizEntity quiz;
  final WatchQuizSubmissionsUseCase _watchSubmissions;
  final WatchClassStudentsUseCase _watchStudents;

  QuizResultsProvider({
    required this.quiz,
    required WatchQuizSubmissionsUseCase watchSubmissions,
    required WatchClassStudentsUseCase watchStudents,
  })  : _watchSubmissions = watchSubmissions,
        _watchStudents = watchStudents {
    _listen();
  }

  StreamSubscription<List<QuizSubmissionEntity>>? _subSub;
  StreamSubscription<List<StudentEntity>>? _stuSub;

  List<StudentEntity> _students = [];
  Map<String, QuizSubmissionEntity> _submissions = {};
  bool _studentsLoaded = false;
  bool _submissionsLoaded = false;
  String? _error;

  String _query = '';
  ResultFilter _filter = ResultFilter.all;
  ResultSort _sort = ResultSort.highest;

  bool get isLoading => !(_studentsLoaded && _submissionsLoaded);
  String? get error => _error;
  ResultFilter get filter => _filter;
  ResultSort get sort => _sort;

  // ───────────── إحصائيات ─────────────

  int get totalStudents => _students.length;

  int get submittedCount =>
      _students.where((s) => _submissions.containsKey(s.uid)).length;

  List<double> get _percents => _students
      .map((s) => ResultRow(s, _submissions[s.uid]).percent)
      .whereType<double>()
      .toList();

  double? get average {
    final p = _percents;
    if (p.isEmpty) return null;
    return p.reduce((a, b) => a + b) / p.length;
  }

  double? get highest {
    final p = _percents;
    return p.isEmpty ? null : p.reduce((a, b) => a > b ? a : b);
  }

  double? get lowest {
    final p = _percents;
    return p.isEmpty ? null : p.reduce((a, b) => a < b ? a : b);
  }

  // ───────────── الصفوف ─────────────

  List<ResultRow> get rows {
    final q = _query.toLowerCase();

    final list = _students
        .map((s) => ResultRow(s, _submissions[s.uid]))
        .where((r) {
      if (_filter == ResultFilter.submitted && !r.submitted) return false;
      if (_filter == ResultFilter.missing && r.submitted) return false;
      if (q.isEmpty) return true;
      return r.student.fullName.toLowerCase().contains(q) ||
          r.student.universityId.toLowerCase().contains(q);
    }).toList();

    int byName(ResultRow a, ResultRow b) => a.student.fullName
        .toLowerCase()
        .compareTo(b.student.fullName.toLowerCase());

    // اللي ليهم درجة الأول، وبعدهم اللي لسه بيتصحح، وآخرهم اللي ماسلّمش
    int rank(ResultRow r) => r.percent != null ? 0 : (r.submitted ? 1 : 2);

    list.sort((a, b) {
      switch (_sort) {
        case ResultSort.name:
          return byName(a, b);
        case ResultSort.highest:
        case ResultSort.lowest:
          final ra = rank(a), rb = rank(b);
          if (ra != rb) return ra.compareTo(rb);
          final pa = a.percent;
          final pb = b.percent;
          if (pa != null && pb != null) {
            final c = _sort == ResultSort.highest
                ? pb.compareTo(pa)
                : pa.compareTo(pb);
            if (c != 0) return c;
          }
          return byName(a, b);
      }
    });

    return list;
  }

  /// الميداليات بتظهر بس لما الترتيب "الأعلى" ومفيش بحث
  bool get showMedals =>
      _sort == ResultSort.highest &&
      _query.isEmpty &&
      _filter != ResultFilter.missing;

  // ───────────── Actions ─────────────

  void setQuery(String v) {
    _query = v.trim();
    notifyListeners();
  }

  void setFilter(ResultFilter v) {
    _filter = v;
    notifyListeners();
  }

  void setSort(ResultSort v) {
    _sort = v;
    notifyListeners();
  }

  void _listen() {
    _subSub = _watchSubmissions(classId: quiz.classId, quizId: quiz.id).listen(
      (list) {
        _submissions = {for (final s in list) s.studentId: s};
        _submissionsLoaded = true;
        notifyListeners();
      },
      onError: (e) {
        _error = e is AppFailure ? e.message : 'Could not load results';
        _submissionsLoaded = true;
        notifyListeners();
      },
    );

    _stuSub = _watchStudents(quiz.classId).listen(
      (list) {
        _students = list;
        _studentsLoaded = true;
        notifyListeners();
      },
      onError: (e) {
        _error = e is AppFailure ? e.message : 'Could not load students';
        _studentsLoaded = true;
        notifyListeners();
      },
    );
  }

  void retry() {
    _error = null;
    _studentsLoaded = false;
    _submissionsLoaded = false;
    notifyListeners();
    _subSub?.cancel();
    _stuSub?.cancel();
    _listen();
  }

  @override
  void dispose() {
    _subSub?.cancel();
    _stuSub?.cancel();
    super.dispose();
  }
}