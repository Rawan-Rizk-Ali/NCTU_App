
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/l10n/app_localizations.dart';
import 'package:nctu_app/features/Attendance/presentation/widgets/quiz_alert_host.dart';
import 'package:nctu_app/features/Attendance/presentation/providers/student_attendance_provider.dart';
import 'package:nctu_app/features/Attendance/presentation/widgets/active_session_card.dart';
import 'package:nctu_app/features/Attendance/presentation/widgets/quiz_entry_flow.dart';
import 'package:nctu_app/features/Attendance/presentation/widgets/watch_active_session_usecase.dart';
import 'package:nctu_app/features/Attendance/presentation/widgets/watch_my_attendance_usecase.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';
import 'package:nctu_app/features/Class%20Management/domain/entities/class_entity.dart';
import 'package:nctu_app/features/Class%20Management/presentation/widgets/details_action_tile.dart';
import 'package:nctu_app/features/QuiezMangament/presentation/pages/student_quizzes_page.dart';
import 'package:nctu_app/features/Sessions/data/data_sources/attendance_remote_data_source.dart';
import 'package:nctu_app/features/Sessions/data/repositories_impl/attendance_repository_impl.dart';
import 'package:provider/provider.dart';

class StudentClassDetailsPage extends StatelessWidget {
  final ClassEntity classEntity;

  const StudentClassDetailsPage({
    super.key,
    required this.classEntity,
  });

  @override
  Widget build(BuildContext context) {
    final studentId = context.read<AuthProvider>().user!.uid;

    return ChangeNotifierProvider<StudentAttendanceProvider>(
      create: (_) {
        final repo = AttendanceRepositoryImpl(
          AttendanceRemoteDataSource(),
        );

        return StudentAttendanceProvider(
          classId: classEntity.id,
          studentId: studentId,
          watchActive: WatchActiveSessionUseCase(repo),
          watchMine: WatchMyAttendanceUseCase(repo),
        );
      },
      child: _StudentClassDetailsView(classEntity: classEntity),
    );
  }
}

class _StudentClassDetailsView extends StatelessWidget {
  final ClassEntity classEntity;

  const _StudentClassDetailsView({
    required this.classEntity,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final provider = context.watch<StudentAttendanceProvider>();
    final hasActiveSession = provider.hasActiveSession;
    final int attended = provider.attendedCount;
    final int total = provider.totalSessions;

    return QuizAlertHost(
      child: Scaffold(
        backgroundColor: colors.screenBackground,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
            children: [
              // App bar
              SizedBox(
                height: 42,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 17,
                          color: colors.primaryText,
                        ),
                      ),
                    ),
                    Text(
                      l10n.classDetails,
                      style: AppTextStyles.pageTitle.copyWith(
                        fontSize: 16,
                        color: colors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Hero
              const Center(child: _HeroIcon()),

              const SizedBox(height: 14),
              const SizedBox(height: 22),

              Text(
                classEntity.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.pageTitle.copyWith(
                  fontSize: 24,
                  color: colors.primaryText,
                ),
              ),

              const SizedBox(height: 8),

              Center(
                child: _LevelChip(text: classEntity.level),
              ),

              const SizedBox(height: 22),

              // Teacher
              _SoftCard(
                child: Row(
                  children: [
                    _TeacherAvatar(name: classEntity.teacherName),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.instructor,
                            style: TextStyle(
                              color: colors.secondaryText,
                              fontSize: 10.5,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            classEntity.teacherName.isEmpty
                                ? l10n.notProvided
                                : classEntity.teacherName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.primaryText,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Attendance ring
              _AttendanceCard(
                attended: attended,
                total: total,
              ),

              // Active session
              if (hasActiveSession) ...[
                const SizedBox(height: 14),

                ActiveSessionCard(
                  onEnterQuiz: (session) =>
                      enterQuizFlow(context, session),
                  onStartQuiz: (session) =>
                      openQuiz(context, session),
                ),
              ],

              const SizedBox(height: 22),

              // About
              _SectionTitle(
                icon: Icons.auto_stories_rounded,
                text: l10n.aboutThisClass,
              ),

              const SizedBox(height: 10),

              _SoftCard(
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    classEntity.description.isEmpty
                        ? l10n.noDataAvailable
                        : classEntity.description,
                    style: TextStyle(
                      color: colors.secondaryText,
                      fontSize: 12.5,
                      height: 1.65,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Available Quizzes
              DetailsActionTile(
                icon: Icons.emoji_events_outlined,
                title: l10n.availableQuizzes,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudentQuizzesPage(
                      classId: classEntity.id,
                      className: classEntity.name,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Hero icon ─────────────────────────

class _HeroIcon extends StatelessWidget {
  const _HeroIcon();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: 128,
      height: 128,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.primaryGreen.withOpacity(0.18),
          width: 1,
        ),
      ),
      child: Container(
        width: 108,
        height: 108,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              colors.primaryGreen.withOpacity(0.16),
              colors.primaryGreen.withOpacity(0.07),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          Icons.school_rounded,
          size: 64,
          color: colors.primaryGreen,
        ),
      ),
    );
  }
}

// ───────────────────────── Level chip ─────────────────────────

class _LevelChip extends StatelessWidget {
  final String text;

  const _LevelChip({required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (text.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: colors.primaryGreen.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: colors.primaryGreen,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ───────────────────────── Teacher avatar ─────────────────────────

class _TeacherAvatar extends StatelessWidget {
  final String name;

  const _TeacherAvatar({required this.name});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? null
        : trimmed[0].toUpperCase();

    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFE9D6),
            Color(0xFFFFCFA6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: colors.surface,
          width: 2,
        ),
      ),
      child: initial == null
          ? Icon(
              Icons.person_rounded,
              size: 20,
              color: Colors.black.withOpacity(0.45),
            )
          : Text(
              initial,
              style: TextStyle(
                color: Colors.black.withOpacity(0.55),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}

// ───────────────────────── Attendance card ─────────────────────────

class _AttendanceCard extends StatelessWidget {
  final int attended;
  final int total;

  const _AttendanceCard({
    required this.attended,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final safeAttended = attended.clamp(0, total);
    final absent = total - safeAttended;
    final ratio = total == 0 ? 0.0 : safeAttended / total;

    return _SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        children: [
          // Ring
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, value, __) {
              return SizedBox(
                width: 96,
                height: 96,
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: value,
                    trackColor: colors.neutral.withOpacity(0.35),
                    color: colors.primaryGreen,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(value * 100).round()}%',
                          style: TextStyle(
                            color: colors.primaryText,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 1),

                        Text(
                          l10n.attendance,
                          style: TextStyle(
                            color: colors.secondaryText,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(width: 18),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.myAttendance,
                  style: TextStyle(
                    color: colors.primaryText,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  total == 0
                      ? l10n.noSessionsYet
                      : l10n.attendedSessions(
                          safeAttended,
                          total,
                        ),
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _LegendPill(
                        color: colors.primaryGreen,
                        label: l10n.present,
                        value: safeAttended,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: _LegendPill(
                        color: colors.danger,
                        label: l10n.absent,
                        value: absent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Legend pill ─────────────────────────

class _LegendPill extends StatelessWidget {
  final Color color;
  final String label;
  final int value;

  const _LegendPill({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 6),

          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.secondaryText,
                fontSize: 10,
              ),
            ),
          ),

          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Ring painter ─────────────────────────

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color color;

  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;

    final center = size.center(Offset.zero);
    final radius = (size.width - stroke) / 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor;

    canvas.drawCircle(center, radius, track);

    if (progress <= 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawArc(
      Rect.fromCircle(
        center: center,
        radius: radius,
      ),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}

// ───────────────────────── Section title ─────────────────────────

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SectionTitle({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: colors.primaryGreen,
        ),

        const SizedBox(width: 7),

        Text(
          text,
          style: TextStyle(
            color: colors.primaryText,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Soft card ─────────────────────────

class _SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SoftCard({
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.neutral.withOpacity(0.5),
        ),
      ),
      child: child,
    );
  }
}
