import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/features/Attendance/presentation/widgets/status_card_shell.dart';

/// Card shown when the student's attendance has been recorded.
class AttendanceSuccessCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AttendanceSuccessCard({
    super.key,
    this.title = 'You are present',
    this.subtitle = 'Your attendance has been recorded',
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return StatusCardShell(
      color: AppColors.primaryGreen,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: Column(
        children: [
          const _SuccessBadge(),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.secondaryText,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(
                    color: AppColors.onPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────── Animated badge ─────────────────────────

class _SuccessBadge extends StatefulWidget {
  const _SuccessBadge();

  @override
  State<_SuccessBadge> createState() => _SuccessBadgeState();
}

class _SuccessBadgeState extends State<_SuccessBadge>
    with TickerProviderStateMixin {
  late final AnimationController _main;
  late final AnimationController _pulse;
  late final Animation<double> _pop;

  @override
  void initState() {
    super.initState();

    _main = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..forward();

    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _pop = Tween<double>(begin: 0.55, end: 1).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0, 0.5, curve: Curves.elasticOut),
      ),
    );
  }

  @override
  void dispose() {
    _main.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 150,
      child: ScaleTransition(
        scale: _pop,
        child: AnimatedBuilder(
          animation: Listenable.merge([_main, _pulse]),
          builder: (_, __) => CustomPaint(
            painter: _SuccessPainter(
              t: _main.value,
              pulse: _pulse.value,
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessPainter extends CustomPainter {
  final double t; // 0..1 main sequence
  final double pulse; // 0..1 looping ripple

  const _SuccessPainter({required this.t, required this.pulse});

  static const _dotColors = [
    AppColors.primaryGreen,
    Color(0xFFFFCFA6),
    Color(0xFFFFC2CF),
    Color(0xFFFFE493),
    Color(0xFFBFDDFB),
  ];

  double _seg(double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const r = 36.0;

    // Soft looping ripples (appear after the main drawing)
    final rippleStrength = _seg(0.75, 1.0);
    if (rippleStrength > 0) {
      for (int k = 0; k < 2; k++) {
        final p = (pulse + k * 0.5) % 1.0;
        canvas.drawCircle(
          c,
          r + 6 + 24 * p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = AppColors.primaryGreen.withValues(
              alpha: 0.16 * (1 - p) * rippleStrength,
            ),
        );
      }
    }

    // Soft fill
    final fillT = Curves.easeOut.transform(_seg(0.25, 0.65));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = AppColors.primaryGreen.withValues(alpha: 0.06 + 0.12 * fillT),
    );

    // Ring sweep
    final ringT = Curves.easeInOutCubic.transform(_seg(0, 0.5));
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * ringT,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = AppColors.primaryGreen,
    );

    // Check mark drawn as one stroke
    final checkT = Curves.easeOutCubic.transform(_seg(0.48, 0.82));
    if (checkT > 0) {
      final path = Path()
        ..moveTo(c.dx - r * 0.38, c.dy + r * 0.02)
        ..lineTo(c.dx - r * 0.09, c.dy + r * 0.31)
        ..lineTo(c.dx + r * 0.42, c.dy - r * 0.27);

      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * checkT),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.primaryGreen,
      );
    }

    // Pastel burst
    final b = _seg(0.55, 1.0);
    if (b > 0 && b < 1) {
      final eased = Curves.easeOutCubic.transform(b);
      for (int i = 0; i < 10; i++) {
        final angle = i * 2 * math.pi / 10 + 0.3;
        final dist = r + 8 + 24 * eased;
        final pos = c + Offset(math.cos(angle), math.sin(angle)) * dist;
        final radius = (i.isEven ? 3.2 : 2.0) * (1 - b * 0.5);

        canvas.drawCircle(
          pos,
          radius,
          Paint()
            ..color = _dotColors[i % _dotColors.length]
                .withValues(alpha: (1 - b).clamp(0.0, 1.0)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SuccessPainter old) =>
      old.t != t || old.pulse != pulse;
}