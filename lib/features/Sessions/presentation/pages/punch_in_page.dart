import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/core/services/location_service.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/attendance_remote_data_source.dart';
import '../../data/repositories_impl/attendance_repository_impl.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/use_cases/punch_in_usecase.dart';
import '../providers/punch_in_provider.dart';
import '../widgets/time_format.dart';

class PunchInPage extends StatelessWidget {
  final SessionEntity session;
  const PunchInPage({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PunchInProvider>(
      create: (_) {
        final repo = AttendanceRepositoryImpl(AttendanceRemoteDataSource());
        return PunchInProvider(
          session: session,
          punchIn: PunchInUseCase(repo, const LocationService()),
        );
      },
      child: const _PunchView(),
    );
  }
}

class _PunchView extends StatelessWidget {
  const _PunchView();

  Future<void> _onPunch(BuildContext context) async {
    final provider = context.read<PunchInProvider>();
    final user = context.read<AuthProvider>().user!;
    final messenger = ScaffoldMessenger.of(context);

    await provider.punch(studentId: user.uid, studentName: user.fullName);

    if (provider.error != null) {
      messenger.showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PunchInProvider>();

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: switch (p.state) {
          PunchState.present => const _ResultView(success: true),
          PunchState.rejected => const _ResultView(success: false),
          _ => _IdleView(onPunch: () => _onPunch(context)),
        },
      ),
    );
  }
}

class _IdleView extends StatelessWidget {
  final VoidCallback onPunch;
  const _IdleView({required this.onPunch});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PunchInProvider>();
    final s = p.session;
    final expired = !s.isActive;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: AppColors.primaryText,
                ),
              ),
            ),
            const Text('Attendance Session', style: AppTextStyles.pageTitle),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
          ),
          child: Column(
            children: [
              Text(
                s.className,
                textAlign: TextAlign.center,
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 4),
              Text(
                '${s.modeLabel} Mode',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 16),
              Text(
                expired ? '00:00' : formatMmSs(p.remaining),
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryText,
                ),
              ),
              Text(
                expired ? 'Session ended' : 'Time remaining',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.radar_rounded,
                      size: 18, color: AppColors.primaryGreen),
                  const SizedBox(width: 6),
                  Text(
                    'Allowed radius: ${s.radiusMeters} m',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.primaryText),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: p.canPunch ? onPunch : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              disabledBackgroundColor:
                  AppColors.primaryGreen.withOpacity(0.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: p.state == PunchState.loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text(
                    'Punch In',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Make sure your location is on\nand you are inside the allowed area.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
          ),
        ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  final bool success;
  const _ResultView({required this.success});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PunchInProvider>();
    final att = p.result!;
    final radius = p.session.radiusMeters;
    final color = success ? AppColors.primaryGreen : AppColors.danger;
    final distance = att.distanceMeters.round();

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.12),
            ),
            child: Icon(
              success ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 64,
              color: color,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            success ? 'Attendance Recorded!' : 'Attendance Rejected',
            style: AppTextStyles.pageTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            success
                ? 'You are marked present'
                : 'You are not within the allowed radius',
            style: const TextStyle(
                fontSize: 13, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
            ),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Distance from teacher',
                  value: success
                      ? '$distance m (within $radius m)'
                      : '$distance m (allowed $radius m)',
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.access_time_rounded,
                  label: 'Time',
                  value: formatHms(att.punchedAt),
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                if (success) {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                } else {
                  context.read<PunchInProvider>().reset();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                success ? 'Back to Home' : 'Try Again',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.secondaryText)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  )),
            ],
          ),
        ),
      ],
    );
  }
}