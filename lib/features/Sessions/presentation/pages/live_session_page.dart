import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Class%20Management/data/data_sources/classes_remote_data_source.dart';
import 'package:nctu_app/features/Class%20Management/data/repositories_impl/classes_repository_impl.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_class_students_usecase.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/attendance_remote_data_source.dart';
import '../../data/repositories_impl/attendance_repository_impl.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/use_cases/end_session_usecase.dart';
import '../../domain/use_cases/watch_attendance_usecase.dart';
import '../../domain/use_cases/watch_session_usecase.dart';
import '../providers/live_session_provider.dart';
import '../widgets/time_format.dart';

class LiveSessionPage extends StatelessWidget {
  final SessionEntity session;
  const LiveSessionPage({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LiveSessionProvider>(
      create: (_) {
        final attRepo = AttendanceRepositoryImpl(AttendanceRemoteDataSource());
        final classesRepo = ClassesRepositoryImpl(ClassesRemoteDataSource());
        return LiveSessionProvider(
          initial: session,
          watchSession: WatchSessionUseCase(attRepo),
          watchAttendance: WatchAttendanceUseCase(attRepo),
          watchStudents: WatchClassStudentsUseCase(classesRepo),
          endSession: EndSessionUseCase(attRepo),
        );
      },
      child: const _LiveView(),
    );
  }
}

class _LiveView extends StatelessWidget {
  const _LiveView();

  Future<void> _onEnd(BuildContext context) async {
    final provider = context.read<LiveSessionProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('End session?'),
        content: const Text(
          'Students who have not punched in will be marked absent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await provider.end();
    if (provider.error != null) {
      messenger.showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LiveSessionProvider>();
    final s = p.session;

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Stack(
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
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Live Session',
                          style: AppTextStyles.pageTitle),
                      const SizedBox(height: 4),
                      Text(
                        '${s.className} • ${s.modeLabel}',
                        style: AppTextStyles.greeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ===== التايمر =====
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    p.isClosed ? Icons.lock_outline : Icons.timer_outlined,
                    size: 18,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    p.isClosed ? 'Closed' : formatMmSs(p.remaining),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${p.presentCount} / ${p.totalCount} present',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: p.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryGreen),
                    )
                  : p.rows.isEmpty
                      ? const Center(
                          child: Text(
                            'No students in this class yet',
                            style: TextStyle(
                                fontSize: 14, color: AppColors.secondaryText),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                          itemCount: p.rows.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) => _LiveRowTile(row: p.rows[i]),
                        ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: p.isClosed
                    ? ElevatedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : OutlinedButton(
                        onPressed: p.isEnding ? null : () => _onEnd(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.danger),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: p.isEnding
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: AppColors.danger),
                              )
                            : const Text(
                                'End Session',
                                style: TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveRowTile extends StatelessWidget {
  final LiveRow row;
  const _LiveRowTile({required this.row});

  @override
  Widget build(BuildContext context) {
    final name = row.student.fullName;
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    late final Color color;
    late final String label;
    switch (row.status) {
      case LiveStatus.present:
        color = AppColors.primaryGreen;
        label = 'Present';
        break;
      case LiveStatus.pending:
        color = AppColors.secondaryText;
        label = 'Pending';
        break;
      case LiveStatus.absent:
        color = AppColors.danger;
        label = 'Absent';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryGreen.withOpacity(0.12),
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}