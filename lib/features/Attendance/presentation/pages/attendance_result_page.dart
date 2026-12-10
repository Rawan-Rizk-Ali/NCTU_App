import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';
import 'package:nctu_app/features/Sessions/presentation/providers/attendance_history_provider.dart';

import '../utils/attendance_excel_exporter.dart';

class AttendanceResultPage extends StatefulWidget {
  final SessionEntity session;
  final SessionAttendanceSummary summary;

  const AttendanceResultPage({
    super.key,
    required this.session,
    required this.summary,
  });

  @override
  State<AttendanceResultPage> createState() => _AttendanceResultPageState();
}

class _AttendanceResultPageState extends State<AttendanceResultPage> {
  StudentAttendanceState? _filter; // null = all
  bool _exporting = false;

  static const _pastels = [
    [Color(0xFFFFE3E8), Color(0xFFFFC2CF)],
    [Color(0xFFE3F1FF), Color(0xFFBFDDFB)],
    [Color(0xFFFFF4CC), Color(0xFFFFE493)],
    [Color(0xFFE9E3FF), Color(0xFFCFC2FA)],
    [Color(0xFFDDF5E8), Color(0xFFB4E6CB)],
    [Color(0xFFFFE9D6), Color(0xFFFFCFA6)],
  ];

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  Color _color(StudentAttendanceState s) {
    switch (s) {
      case StudentAttendanceState.present:
        return AppColors.primaryGreen;
      case StudentAttendanceState.absent:
        return AppColors.danger;
      case StudentAttendanceState.rejected:
        return Colors.orange.shade700;
      case StudentAttendanceState.notCheckedIn:
        return AppColors.secondaryText;
    }
  }

  String _label(StudentAttendanceState s) {
    switch (s) {
      case StudentAttendanceState.present:
        return 'Present';
      case StudentAttendanceState.absent:
        return 'Absent';
      case StudentAttendanceState.rejected:
        return 'Rejected';
      case StudentAttendanceState.notCheckedIn:
        return 'Pending';
    }
  }

  int _count(StudentAttendanceState s) =>
      widget.summary.records.where((r) => r.state == s).length;


Future<void> _export() async {
  if (_exporting) return;

  setState(() => _exporting = true);

  String? savedPath;
  String? errorMessage;

  try {
    savedPath = await AttendanceExcelExporter.export(
      session: widget.session,
      summary: widget.summary,
    );
  } catch (e, stackTrace) {
    debugPrint('EXCEL EXPORT ERROR: $e');
    debugPrint('$stackTrace');

    errorMessage = e.toString();
  }

  if (!mounted) return;

  setState(() => _exporting = false);

  if (errorMessage != null) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Could not export the Excel file.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );

    return;
  }

  final location = savedPath?.trim();

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.primaryGreen,
          size: 45,
        ),
        title: const Text(
          'Excel Exported Successfully!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your attendance report has been saved.',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Saved Location:',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 7),

            SelectableText(
              location != null && location.isNotEmpty
                  ? location
                  : 'Downloads folder. Open Files and search for your attendance report.',
              style: const TextStyle(
                color: AppColors.primaryGreen,
                fontSize: 12,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 12),

            const Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 17,
                  color: AppColors.primaryGreen,
                ),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Excel (.xlsx)',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Done'),
            ),
          ),
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final session = widget.session;
    final d = session.startedAt;
    final date = '${d.day} ${_months[d.month - 1]} ${d.year}';

    final ratio = summary.total == 0 ? 0.0 : summary.present / summary.total;

    final records = _filter == null
        ? summary.records
        : summary.records.where((r) => r.state == _filter).toList();

    final tabs = <StudentAttendanceState>[
      StudentAttendanceState.present,
      StudentAttendanceState.absent,
      if (_count(StudentAttendanceState.rejected) > 0)
        StudentAttendanceState.rejected,
      if (_count(StudentAttendanceState.notCheckedIn) > 0)
        StudentAttendanceState.notCheckedIn,
    ];

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 18, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 17,
                      color: AppColors.primaryText,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Attendance Result',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${session.className} · $date',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                children: [
                  // Summary card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.neutral.withOpacity(0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 78,
                          height: 78,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox.expand(
                                child: CircularProgressIndicator(
                                  value: ratio,
                                  strokeWidth: 6,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor:
                                      AppColors.neutral.withOpacity(0.35),
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                              Text(
                                '${(ratio * 100).round()}%',
                                style: const TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${summary.present} of ${summary.total} students attended',
                                style: const TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final s in tabs)
                                    _MiniPill(
                                      color: _color(s),
                                      text: '${_label(s)} ${_count(s)}',
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Export button
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _exporting ? null : _export,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: _exporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.table_view_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                      label: const Text(
                        'Export to Excel',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Filter chips
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _FilterChip(
                          text: 'All ${summary.total}',
                          color: AppColors.primaryText,
                          selected: _filter == null,
                          onTap: () => setState(() => _filter = null),
                        ),
                        for (final s in tabs) ...[
                          const SizedBox(width: 8),
                          _FilterChip(
                            text: '${_label(s)} ${_count(s)}',
                            color: _color(s),
                            selected: _filter == s,
                            onTap: () => setState(() => _filter = s),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Students list
                  if (records.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Center(
                        child: Text(
                          'No students here 🐥',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.neutral.withOpacity(0.5),
                        ),
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < records.length; i++) ...[
                            _StudentRow(
                              record: records[i],
                              color: _color(records[i].state),
                              label: _label(records[i].state),
                              pastel: _pastels[
                                  (records[i].student.fullName.trim().isEmpty
                                          ? 0
                                          : records[i]
                                              .student
                                              .fullName
                                              .trim()
                                              .codeUnitAt(0)) %
                                      _pastels.length],
                            ),
                            if (i != records.length - 1)
                              Divider(
                                height: 1,
                                color: AppColors.neutral.withOpacity(0.4),
                              ),
                          ],
                        ],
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
}

class _MiniPill extends StatelessWidget {
  final Color color;
  final String text;

  const _MiniPill({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String text;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.text,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? color.withOpacity(0.55)
                : AppColors.neutral.withOpacity(0.6),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? color : AppColors.secondaryText,
          ),
        ),
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  final StudentAttendanceRecord record;
  final Color color;
  final String label;
  final List<Color> pastel;

  const _StudentRow({
    required this.record,
    required this.color,
    required this.label,
    required this.pastel,
  });

  @override
  Widget build(BuildContext context) {
    final name = record.student.fullName.trim();
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: pastel,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Text(
              initial,
              style: TextStyle(
                color: Colors.black.withOpacity(0.55),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name.isEmpty ? 'Unknown Student' : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}