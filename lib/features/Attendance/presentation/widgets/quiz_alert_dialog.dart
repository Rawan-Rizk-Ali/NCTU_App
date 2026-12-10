import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/services/location_service.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';
import 'package:nctu_app/features/Sessions/data/data_sources/attendance_remote_data_source.dart';
import 'package:nctu_app/features/Sessions/data/repositories_impl/attendance_repository_impl.dart';
import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';
import 'package:nctu_app/features/Sessions/domain/use_cases/punch_in_usecase.dart';
import 'package:nctu_app/features/Sessions/presentation/providers/punch_in_provider.dart';
import 'package:nctu_app/features/Sessions/presentation/widgets/time_format.dart';
import 'package:provider/provider.dart';

/// الـ alert اللي بيظهر للطالب لما الدكتور يبدأ كويز.
/// بيرجّع true (عن طريق Navigator.pop) لو الطالب اتأكد إنه في مكان الدكتور
class QuizAlertDialog extends StatelessWidget {
  final SessionEntity session;
  const QuizAlertDialog({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PunchInProvider>(
      create: (_) => PunchInProvider(
        session: session,
        punchIn: PunchInUseCase(
          AttendanceRepositoryImpl(AttendanceRemoteDataSource()),
          const LocationService(),
        ),
      ),
      child: const _AlertBody(),
    );
  }
}

class _AlertBody extends StatelessWidget {
  const _AlertBody();

  Future<void> _enter(BuildContext context) async {
    final provider = context.read<PunchInProvider>();
    final user = context.read<AuthProvider>().user!;

    if (provider.state == PunchState.rejected) provider.reset();

    await provider.punch(studentId: user.uid, studentName: user.fullName);

    if (!context.mounted) return;
    if (provider.state == PunchState.present) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PunchInProvider>();
    final s = p.session;

    final rejected = p.state == PunchState.rejected;
    final loading = p.state == PunchState.loading;
    final expired = !s.isActive;
    final color = rejected ? AppColors.danger : AppColors.primaryGreen;
    final distance = p.result?.distanceMeters.round();

    final String title;
    final String message;

    if (expired) {
      title = 'Quiz session ended';
      message = 'This quiz is no longer open.';
    } else if (rejected) {
      title = "You can't enter the quiz now";
      message = 'You are not at the quiz location.\n'
          'You are $distance m away (allowed ${s.radiusMeters} m).';
    } else {
      title = 'A quiz has started';
      message = '${s.quizTitle ?? 'Quiz'}\n'
          "You must be at the teacher's location to enter.";
    }

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      contentPadding: const EdgeInsets.fromLTRB(22, 24, 22, 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
            ),
            child: Icon(
              rejected ? Icons.location_off_rounded : Icons.quiz_rounded,
              size: 32,
              color: color,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.secondaryText,
            ),
          ),
          if (!expired && !rejected) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 13,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    formatMmSs(p.remaining),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (p.error != null) ...[
            const SizedBox(height: 12),
            Text(
              p.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.danger),
            ),
          ],
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.of(context).pop(false),
          child: const Text(
            'Close',
            style: TextStyle(color: AppColors.secondaryText),
          ),
        ),
        SizedBox(
          height: 42,
          child: ElevatedButton(
            onPressed: (loading || expired) ? null : () => _enter(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              disabledBackgroundColor: color.withValues(alpha: 0.5),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.onPrimary,
                    ),
                  )
                : Text(
                    rejected ? 'Try Again' : 'Enter Quiz',
                    style: const TextStyle(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}