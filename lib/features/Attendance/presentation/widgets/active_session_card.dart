import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';
import 'package:nctu_app/features/Sessions/presentation/pages/punch_in_page.dart';
import 'package:nctu_app/features/Sessions/presentation/widgets/time_format.dart';
import 'package:provider/provider.dart';

import '../providers/student_attendance_provider.dart';
import 'attendance_rejected_card.dart';
import 'attendance_success_card.dart';

class ActiveSessionCard extends StatelessWidget {
  /// بيتنادى لما الطالب يدوس Start Quiz بعد ما يتأكد حضوره
  final void Function(SessionEntity session)? onStartQuiz;

  /// بيتنادى لما الطالب يدوس Enter Quiz (أو Try Again) في جلسة كويز
  final void Function(SessionEntity session)? onEnterQuiz;

  const ActiveSessionCard({super.key, this.onStartQuiz, this.onEnterQuiz});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<StudentAttendanceProvider>();
    final session = p.activeSession;
    if (session == null) return const SizedBox.shrink();

    final isQuiz = session.isQuizSession;
    final quizTitle = session.quizTitle ?? '';

    void openPunchIn() {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PunchInPage(session: session)),
      );
    }

    void enter() {
      if (isQuiz && onEnterQuiz != null) {
        onEnterQuiz!(session);
      } else {
        openPunchIn();
      }
    }

    // ===== تم الحضور =====
    if (p.isPresent) {
      final canStart = isQuiz && onStartQuiz != null;

      return AttendanceSuccessCard(
        subtitle: isQuiz
            ? (quizTitle.isEmpty
                ? 'Your quiz is ready'
                : 'Your quiz is ready: $quizTitle')
            : 'Your attendance has been recorded',
        actionLabel: canStart ? 'Start Quiz' : null,
        onAction: canStart ? () => onStartQuiz!(session) : null,
      );
    }

    // ===== الحضور اترفض (برة النطاق) =====
    if (p.wasRejected) {
      return AttendanceRejectedCard(
        remainingLabel: formatMmSs(session.remaining),
        onRetry: enter,
      );
    }

    // ===== جلسة مفتوحة =====
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.primaryGreen.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isQuiz ? Icons.quiz_rounded : Icons.location_on_rounded,
                  color: AppColors.primaryGreen,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isQuiz ? 'Quiz is open' : 'Attendance is open',
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 14),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      size: 12,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formatMmSs(session.remaining),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isQuiz
                ? '${quizTitle.isEmpty ? 'Quiz' : quizTitle} • '
                    "Be at the teacher's location • Radius ${session.radiusMeters} m"
                : '${session.modeLabel} • Allowed radius ${session.radiusMeters} m',
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: enter,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                isQuiz ? 'Enter Quiz' : 'Punch In',
                style: const TextStyle(
                  color: AppColors.onPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}