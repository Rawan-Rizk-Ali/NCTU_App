import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Class%20Management/data/data_sources/classes_remote_data_source.dart';
import 'package:nctu_app/features/Class%20Management/data/repositories_impl/classes_repository_impl.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_class_students_usecase.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/quiz_results_remote_data_source.dart';
import '../../data/repositories_impl/quiz_results_repository_impl.dart';
import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_submission_entity.dart';
import '../../domain/use_cases/watch_quiz_submissions_usecase.dart';
import '../providers/quiz_results_provider.dart';

const Color _orange = Color(0xFFE39A6B);
const Color _gold = Color(0xFFE2B33D);
const Color _silver = Color(0xFF9EA7B3);
const Color _bronze = Color(0xFFC98A5B);

Color _levelColor(double p) {
  if (p >= 0.7) return AppColors.primaryGreen;
  if (p >= 0.5) return _orange;
  return AppColors.danger;
}

String _pct(double p) => '${(p * 100).round()}%';

class QuizResultsPage extends StatelessWidget {
  final QuizEntity quiz;
  final String className;

  const QuizResultsPage({
    super.key,
    required this.quiz,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<QuizResultsProvider>(
      create: (_) => QuizResultsProvider(
        quiz: quiz,
        watchSubmissions: WatchQuizSubmissionsUseCase(
          QuizResultsRepositoryImpl(QuizResultsRemoteDataSource()),
        ),
        watchStudents: WatchClassStudentsUseCase(
          ClassesRepositoryImpl(ClassesRemoteDataSource()),
        ),
      ),
      child: _ResultsView(className: className),
    );
  }
}

class _ResultsView extends StatelessWidget {
  final String className;
  const _ResultsView({required this.className});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<QuizResultsProvider>();

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ===== الهيدر =====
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          p.quiz.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.pageTitle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          className,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.greeting,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _Body(provider: p)),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final QuizResultsProvider provider;
  const _Body({required this.provider});

  @override
  Widget build(BuildContext context) {
    final p = provider;

    if (p.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryGreen),
      );
    }

    if (p.error != null && p.totalStudents == 0) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.error!, style: AppTextStyles.cardTitle),
            const SizedBox(height: 12),
            TextButton(
              onPressed: p.retry,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryGreen,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (p.totalStudents == 0) {
      return const Center(
        child: Text(
          'No students in this class yet',
          style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
        ),
      );
    }

    final rows = p.rows;

    // item 0 = الهيدر (ملخص + بحث + فلاتر)، والباقي صفوف الطلاب
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: rows.isEmpty ? 2 : rows.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) return const _TopSection();

        if (rows.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: Text(
                'No students found',
                style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
              ),
            ),
          );
        }

        final index = i - 1;
        final row = rows[index];
        final medal =
            p.showMedals && row.percent != null && index < 3 ? index : null;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _StudentResultCard(
            key: ValueKey(row.student.uid),
            row: row,
            medalIndex: medal,
          ),
        );
      },
    );
  }
}

// ───────────────────────── الجزء العلوي ─────────────────────────

class _TopSection extends StatelessWidget {
  const _TopSection();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<QuizResultsProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SummaryCard(
          average: p.average,
          submitted: p.submittedCount,
          total: p.totalStudents,
          highest: p.highest,
          lowest: p.lowest,
        ),
        const SizedBox(height: 16),
        const _SearchField(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All (${p.totalStudents})',
                      selected: p.filter == ResultFilter.all,
                      onTap: () => p.setFilter(ResultFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Submitted (${p.submittedCount})',
                      selected: p.filter == ResultFilter.submitted,
                      onTap: () => p.setFilter(ResultFilter.submitted),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Missing (${p.totalStudents - p.submittedCount})',
                      selected: p.filter == ResultFilter.missing,
                      onTap: () => p.setFilter(ResultFilter.missing),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<ResultSort>(
              tooltip: 'Sort',
              initialValue: p.sort,
              onSelected: p.setSort,
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              icon: const Icon(
                Icons.sort_rounded,
                color: AppColors.primaryGreen,
              ),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: ResultSort.highest,
                  child: Text('Highest score'),
                ),
                PopupMenuItem(
                  value: ResultSort.lowest,
                  child: Text('Lowest score'),
                ),
                PopupMenuItem(
                  value: ResultSort.name,
                  child: Text('Name (A-Z)'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final double? average;
  final int submitted;
  final int total;
  final double? highest;
  final double? lowest;

  const _SummaryCard({
    required this.average,
    required this.submitted,
    required this.total,
    required this.highest,
    required this.lowest,
  });

  @override
  Widget build(BuildContext context) {
    final avg = average ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryGreen.withOpacity(0.14),
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primaryGreen.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: avg),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, value, __) => SizedBox(
              width: 104,
              height: 104,
              child: CustomPaint(
                painter: _RingPainter(
                  progress: value,
                  color:
                      average == null ? AppColors.neutral : _levelColor(avg),
                  trackColor: AppColors.neutral.withOpacity(0.35),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        average == null ? '--' : _pct(value),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const Text(
                        'average',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: [
                _MiniStat(
                  icon: Icons.how_to_reg_rounded,
                  label: 'Submitted',
                  value: '$submitted / $total',
                  color: AppColors.primaryGreen,
                ),
                const SizedBox(height: 8),
                _MiniStat(
                  icon: Icons.emoji_events_rounded,
                  label: 'Highest',
                  value: highest == null ? '--' : _pct(highest!),
                  color: _gold,
                ),
                const SizedBox(height: 8),
                _MiniStat(
                  icon: Icons.trending_down_rounded,
                  label: 'Lowest',
                  value: lowest == null ? '--' : _pct(lowest!),
                  color: AppColors.danger,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final center = size.center(Offset.zero);
    final radius = (size.width - stroke) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = trackColor,
    );

    if (progress <= 0) return;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}

// ───────────────────────── بحث + فلاتر ─────────────────────────

class _SearchField extends StatefulWidget {
  const _SearchField();

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: (v) {
        setState(() {});
        context.read<QuizResultsProvider>().setQuery(v);
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search student...',
        hintStyle:
            const TextStyle(fontSize: 14, color: AppColors.secondaryText),
        prefixIcon:
            const Icon(Icons.search_rounded, color: AppColors.secondaryText),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: AppColors.secondaryText,
                ),
                onPressed: () {
                  _controller.clear();
                  setState(() {});
                  context.read<QuizResultsProvider>().setQuery('');
                },
              ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.6),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primaryGreen.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.primaryGreen
                : AppColors.neutral.withOpacity(0.8),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.primaryText,
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── كارت الطالب ─────────────────────────

class _StudentResultCard extends StatelessWidget {
  final ResultRow row;
  final int? medalIndex;

  const _StudentResultCard({
    super.key,
    required this.row,
    required this.medalIndex,
  });

  Color? get _medalColor {
    switch (medalIndex) {
      case 0:
        return _gold;
      case 1:
        return _silver;
      case 2:
        return _bronze;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = row.student;
    final sub = row.submission;
    final percent = row.percent;
    final medal = _medalColor;
    final initial = s.fullName.isEmpty ? '?' : s.fullName[0].toUpperCase();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: medal?.withOpacity(0.7) ?? AppColors.neutral.withOpacity(0.6),
          width: medal == null ? 1 : 1.4,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryGreen.withOpacity(0.12),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (medal != null)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: medal,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.surface, width: 1.5),
                        ),
                        child: Text(
                          '${medalIndex! + 1}',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.universityId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _trailing(percent, sub),
            ],
          ),
          if (percent != null) ...[
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: percent),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, value, __) => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 7,
                  backgroundColor: AppColors.neutral.withOpacity(0.4),
                  color: _levelColor(percent),
                ),
              ),
            ),
          ],
          if (sub != null && sub.writtenCount > 0) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: _orange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.edit_note_rounded,
                        size: 14, color: _orange),
                    const SizedBox(width: 4),
                    Text(
                      'Written pending (${sub.writtenCount})',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: _orange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _trailing(double? percent, QuizSubmissionEntity? sub) {
    if (sub == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.secondaryText.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Not submitted',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppColors.secondaryText,
          ),
        ),
      );
    }

    if (percent == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: _orange.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          sub.graded ? 'Written only' : 'Grading...',
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: _orange,
          ),
        ),
      );
    }

    final color = _levelColor(percent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '${sub.mcqScore} / ${sub.mcqTotal}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          _pct(percent),
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }
}