import 'package:flutter/material.dart';
import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';
import 'package:provider/provider.dart';

import '../providers/student_attendance_provider.dart';
import 'quiz_entry_flow.dart';

class QuizAlertHost extends StatefulWidget {
  final Widget child;
  const QuizAlertHost({super.key, required this.child});

  @override
  State<QuizAlertHost> createState() => _QuizAlertHostState();
}

class _QuizAlertHostState extends State<QuizAlertHost> {
  String? _alertedSessionId;

  @override
  Widget build(BuildContext context) {
    final session = context.select<StudentAttendanceProvider, SessionEntity?>(
      (p) => p.activeSession,
    );
    final isPresent = context.select<StudentAttendanceProvider, bool>(
      (p) => p.isPresent,
    );
    final checked = context.select<StudentAttendanceProvider, bool>(
      (p) => p.attendanceChecked,
    );

    // بنستنى لحد ما نعرف حضور الطالب، عشان الـ alert ميظهرش لواحد حاضر فعلًا
    if (checked &&
        session != null &&
        session.isQuizSession &&
        !isPresent &&
        _alertedSessionId != session.id) {
      _alertedSessionId = session.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) enterQuizFlow(context, session);
      });
    }

    return widget.child;
  }
}