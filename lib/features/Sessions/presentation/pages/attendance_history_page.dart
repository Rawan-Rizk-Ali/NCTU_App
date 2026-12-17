
import 'package:flutter/material.dart';
import 'package:nctu_app/features/Attendance/presentation/pages/attendance_result_page.dart';
import 'package:provider/provider.dart';

import 'package:nctu_app/core/constant/app_color.dart';

import 'package:nctu_app/features/Class%20Management/data/data_sources/classes_remote_data_source.dart';
import 'package:nctu_app/features/Class%20Management/data/repositories_impl/classes_repository_impl.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_class_students_usecase.dart';

import '../../data/data_sources/attendance_remote_data_source.dart';
import '../../data/repositories_impl/attendance_repository_impl.dart';

import '../../domain/entities/session_entity.dart';
import '../../domain/use_cases/watch_teacher_sessions_usecase.dart';
import '../../domain/use_cases/watch_attendance_usecase.dart';

import '../providers/attendance_history_provider.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String _formatDate(DateTime d) =>
    '${d.day} ${_months[d.month - 1].substring(0, 3)} ${d.year}';

String _formatTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

// ───────────────────────── Page ─────────────────────────

class AttendanceHistoryPage extends StatelessWidget {
  final String teacherId;

  const AttendanceHistoryPage({super.key, required this.teacherId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AttendanceHistoryProvider>(
      create: (_) {
        final attendanceRepository =
            AttendanceRepositoryImpl(AttendanceRemoteDataSource());
        final classesRepository =
            ClassesRepositoryImpl(ClassesRemoteDataSource());

        final provider = AttendanceHistoryProvider(
          WatchTeacherSessionsUseCase(attendanceRepository),
          WatchAttendanceUseCase(attendanceRepository),
          WatchClassStudentsUseCase(classesRepository),
        );

        provider.loadSessions(teacherId);
        return provider;
      },
      child: const _AttendanceHistoryView(),
    );
  }
}

class _AttendanceHistoryView extends StatefulWidget {
  const _AttendanceHistoryView();

  @override
  State<_AttendanceHistoryView> createState() =>
      _AttendanceHistoryViewState();
}

class _AttendanceHistoryViewState extends State<_AttendanceHistoryView> {
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final provider = context.watch<AttendanceHistoryProvider>();

    final classes = provider.classes;
    final classId = provider.selectedClassId;
    final daysWithSessions = provider.daysWithSessions;
    final daySessions = provider.filteredSessions;

    void pick(String id) {
      provider.selectClass(id);
      setState(() {
        _visibleMonth = DateTime(
          provider.selectedDate.year,
          provider.selectedDate.month,
        );
      });
    }

    return Scaffold(
      backgroundColor: colors.screenBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: provider.isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: colors.primaryGreen,
                        strokeWidth: 2.5,
                      ),
                    )
                  : provider.error != null
                      ? _MessageState(
                          emoji: '🥺',
                          title: 'Something went wrong',
                          subtitle: provider.error!,
                        )
                      : classId == null
                          ? _ClassChooser(
                              classes: classes,
                              onSelect: pick,
                            )
                          : ListView(
                              padding:
                                  const EdgeInsets.fromLTRB(18, 4, 18, 28),
                              children: [
                                // Class chips (small, centered)
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final c in classes)
                                      _ClassChip(
                                        item: c,
                                        selected: c.id == classId,
                                        onTap: () => pick(c.id),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 18),

                                const _StepLabel(
                                  number: '1',
                                  text: 'Pick a day',
                                ),
                                const SizedBox(height: 9),
                                _MiniCalendar(
                                  month: _visibleMonth,
                                  selected: provider.selectedDate,
                                  markedDays: daysWithSessions,
                                  onMonthChanged: (m) =>
                                      setState(() => _visibleMonth = m),
                                  onSelect: provider.selectDate,
                                ),
                                const SizedBox(height: 18),

                                _StepLabel(
                                  number: '2',
                                  text:
                                      'Attendance · ${_formatDate(provider.selectedDate)}',
                                ),
                                const SizedBox(height: 10),

                                if (daySessions.isEmpty)
                                  const _MessageState(
                                    emoji: '🐥',
                                    title: 'No sessions on this day',
                                    subtitle:
                                        'Days with a little dot have sessions.',
                                    compact: true,
                                  )
                                else
                                  ...daySessions.map(
                                    (s) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: _SessionCard(
                                        key: ValueKey('${s.classId}_${s.id}'),
                                        session: s,
                                        provider: provider,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 18, 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: colors.primaryText,
              size: 17,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attendance History',
                  style: TextStyle(
                    color: colors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'See who showed up 🌿',
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Step label ─────────────────────────

class _StepLabel extends StatelessWidget {
  final String number;
  final String text;

  const _StepLabel({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryGreen.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: TextStyle(
              color: colors.primaryGreen,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: colors.primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Class chooser ─────────────────────────

class _ClassChooser extends StatelessWidget {
  final List<HistoryClassOption> classes;
  final ValueChanged<String> onSelect;

  const _ClassChooser({
    required this.classes,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (classes.isEmpty) {
      return const _MessageState(
        emoji: '🐥',
        title: 'No attendance history yet',
        subtitle: 'Your previous sessions will appear here.',
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primaryGreen.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Text('🐣', style: TextStyle(fontSize: 28)),
            ),
            const SizedBox(height: 14),
            Text(
              'Choose a class',
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Then a tiny calendar will pop up',
              style: TextStyle(
                color: colors.secondaryText,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in classes)
                  _ClassChip(
                    item: c,
                    selected: false,
                    onTap: () => onSelect(c.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassChip extends StatelessWidget {
  final HistoryClassOption item;
  final bool selected;
  final VoidCallback onTap;

  const _ClassChip({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryGreen.withOpacity(0.12)
              : colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? colors.primaryGreen.withOpacity(0.55)
                : colors.neutral.withOpacity(0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.menu_book_rounded,
              size: 13,
              color: colors.primaryGreen,
            ),
            const SizedBox(width: 6),
            Text(
              item.name,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selected
                    ? colors.primaryGreen
                    : colors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Mini calendar ─────────────────────────

class _MiniCalendar extends StatelessWidget {
  final DateTime month;
  final DateTime selected;
  final Set<DateTime> markedDays;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onSelect;

  const _MiniCalendar({
    required this.month,
    required this.selected,
    required this.markedDays,
    required this.onMonthChanged,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final first = DateTime(month.year, month.month, 1);
    final leading = first.weekday % 7;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final totalCells = ((leading + daysInMonth) / 7).ceil() * 7;

    final canGoNext = DateTime(month.year, month.month + 1)
        .isBefore(DateTime(now.year, now.month + 1));
    final canGoPrev = month.isAfter(DateTime(2020, 1));

    final rows = <Widget>[];
    for (int r = 0; r < totalCells ~/ 7; r++) {
      rows.add(
        Row(
          children: List.generate(7, (c) {
            final dayNum = r * 7 + c - leading + 1;
            if (dayNum < 1 || dayNum > daysInMonth) {
              return const Expanded(child: SizedBox(height: 32));
            }

            final date = DateTime(month.year, month.month, dayNum);
            final isFuture = date.isAfter(today);
            final isSelected = _sameDay(date, selected);
            final isToday = _sameDay(date, today);
            final hasSession = markedDays.contains(date);

            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: isFuture ? null : () => onSelect(date),
                child: SizedBox(
                  height: 32,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colors.primaryGreen.withOpacity(0.16)
                            : null,
                        borderRadius: BorderRadius.circular(10),
                        border: isToday && !isSelected
                            ? Border.all(
                                color: colors.primaryGreen.withOpacity(0.6),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: isSelected || hasSession
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? colors.primaryGreen
                                  : isFuture
                                      ? colors.secondaryText.withOpacity(0.35)
                                      : colors.primaryText,
                            ),
                          ),
                          if (hasSession)
                            Positioned(
                              bottom: 3,
                              child: Container(
                                width: 3.5,
                                height: 3.5,
                                decoration: BoxDecoration(
                                  color: colors.primaryGreen,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.neutral.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: colors.primaryGreen.withOpacity(0.03),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month header
          Row(
            children: [
              _NavBtn(
                icon: Icons.chevron_left_rounded,
                enabled: canGoPrev,
                onTap: () =>
                    onMonthChanged(DateTime(month.year, month.month - 1)),
              ),
              Expanded(
                child: Text(
                  '${_months[month.month - 1]} ${month.year}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.primaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              _NavBtn(
                icon: Icons.chevron_right_rounded,
                enabled: canGoNext,
                onTap: () =>
                    onMonthChanged(DateTime(month.year, month.month + 1)),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Weekday letters
          Row(
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: colors.secondaryText.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 2),

          ...rows,
        ],
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _NavBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: colors.primaryGreen.withOpacity(enabled ? 0.1 : 0.04),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled
              ? colors.primaryGreen
              : colors.secondaryText.withOpacity(0.3),
        ),
      ),
    );
  }
}

// ───────────────────────── Session card ─────────────────────────

class _SessionCard extends StatefulWidget {
  final SessionEntity session;
  final AttendanceHistoryProvider provider;

  const _SessionCard({
    super.key,
    required this.session,
    required this.provider,
  });

  @override
  State<_SessionCard> createState() => _SessionCardState();
}

class _SessionCardState extends State<_SessionCard> {
  @override
  void initState() {
    super.initState();

    // Load students' attendance automatically
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.provider.loadSessionDetails(widget.session);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final session = widget.session;
    final provider = widget.provider;

    final isActive = session.isActive;
    final isCompleted = session.status == SessionStatus.closed;
    final statusLabel =
        isCompleted ? 'Completed' : (isActive ? 'Active' : 'Ended');
    final statusColor =
        isActive ? colors.primaryGreen : colors.secondaryText;

    final summary = provider.summaryFor(session);
    final isLoading = provider.isLoadingDetails(session);
    final error = provider.detailsError(session);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.neutral.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: colors.primaryGreen,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.className,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.primaryText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatTime(session.startedAt)} · ${session.modeLabel}',
                      style: TextStyle(
                        color: colors.secondaryText,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Meta chips
          Row(
            children: [
              _MetaChip(
                icon: Icons.radar_rounded,
                text: '${session.radiusMeters} m',
              ),
              const SizedBox(width: 7),
              _MetaChip(
                icon: Icons.timer_outlined,
                text: '${session.durationSeconds ~/ 60} min',
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (error != null)
            Center(
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.danger,
                  fontSize: 11,
                ),
              ),
            )
          else if (isLoading || summary == null)
            Padding(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: colors.primaryGreen,
                    strokeWidth: 2.2,
                  ),
                ),
              ),
            )
          else if (summary.records.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Text(
                  'No enrolled students in this class 🐥',
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 11.5,
                  ),
                ),
              ),
            )
          else ...[
            _CountsRow(summary: summary),

            const SizedBox(height: 12),

            // Full result + Excel export
            SizedBox(
              width: double.infinity,
              height: 40,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AttendanceResultPage(
                      session: session,
                      summary: summary,
                    ),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: colors.primaryGreen.withOpacity(0.4),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 16,
                  color: colors.primaryGreen,
                ),
                label: Text(
                  'Full result & Excel',
                  style: TextStyle(
                    color: colors.primaryGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: summary.records.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 6,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (_, i) =>
                  _StudentTile(record: summary.records[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaChip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.screenBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colors.primaryGreen),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Counts ─────────────────────────

class _CountsRow extends StatelessWidget {
  final SessionAttendanceSummary summary;

  const _CountsRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final items = <Widget>[
      _CountPill(
        label: 'Present',
        count: summary.present,
        color: colors.primaryGreen,
      ),
      _CountPill(
        label: 'Absent',
        count: summary.absent,
        color: colors.danger,
      ),
      _CountPill(
        label: 'Rejected',
        count: summary.rejected,
        color: Colors.orange.shade700,
      ),
      if (summary.notCheckedIn > 0)
        _CountPill(
          label: 'Pending',
          count: summary.notCheckedIn,
          color: colors.secondaryText,
        ),
    ];

    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          Expanded(child: items[i]),
          if (i != items.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _CountPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _CountPill({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.85),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Student tile ─────────────────────────

class _StudentTile extends StatelessWidget {
  final StudentAttendanceRecord record;

  const _StudentTile({required this.record});

  static const _pastels = [
    [Color(0xFFFFE3E8), Color(0xFFFFC2CF)],
    [Color(0xFFE3F1FF), Color(0xFFBFDDFB)],
    [Color(0xFFFFF4CC), Color(0xFFFFE493)],
    [Color(0xFFE9E3FF), Color(0xFFCFC2FA)],
    [Color(0xFFDDF5E8), Color(0xFFB4E6CB)],
    [Color(0xFFFFE9D6), Color(0xFFFFCFA6)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    Color color;
    IconData badge;

    switch (record.state) {
      case StudentAttendanceState.present:
        color = colors.primaryGreen;
        badge = Icons.check_rounded;
        break;
      case StudentAttendanceState.absent:
        color = colors.danger;
        badge = Icons.close_rounded;
        break;
      case StudentAttendanceState.rejected:
        color = Colors.orange.shade700;
        badge = Icons.location_off_rounded;
        break;
      case StudentAttendanceState.notCheckedIn:
        color = colors.secondaryText;
        badge = Icons.more_horiz_rounded;
        break;
    }

    final name = record.student.fullName.trim();
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final firstName = name.isEmpty ? 'Student' : name.split(' ').first;
    final pair =
        _pastels[(name.isEmpty ? 0 : name.codeUnitAt(0)) % _pastels.length];

    final isAbsent = record.state == StudentAttendanceState.absent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Ring + avatar
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withOpacity(isAbsent ? 0.35 : 0.7),
                    width: 1.5,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: pair,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: Colors.black.withOpacity(0.55),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              // Status badge
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.surface,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    badge,
                    size: 10,
                    color: colors.surface,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Text(
          firstName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.primaryText,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Empty / error state ─────────────────────────

class _MessageState extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final bool compact;

  const _MessageState({
    required this.emoji,
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryGreen.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 26),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.primaryText,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.secondaryText,
            fontSize: 11,
            height: 1.4,
          ),
        ),
      ],
    );

    return compact
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Center(child: content),
          )
        : Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: content,
            ),
          );
  }
}
