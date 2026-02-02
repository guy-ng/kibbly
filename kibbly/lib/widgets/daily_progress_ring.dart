import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// Circular progress indicator showing today's points vs daily target.
/// Animated fill with center number — game HUD style.
class DailyProgressRing extends StatefulWidget {
  final int currentPoints;
  final int targetPoints;
  final double size;
  final double strokeWidth;
  final Color? ringColor;
  final Color? backgroundColor;

  const DailyProgressRing({
    super.key,
    required this.currentPoints,
    required this.targetPoints,
    this.size = 64,
    this.strokeWidth = 6,
    this.ringColor,
    this.backgroundColor,
  });

  @override
  State<DailyProgressRing> createState() => _DailyProgressRingState();
}

class _DailyProgressRingState extends State<DailyProgressRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  double get _progress =>
      widget.targetPoints > 0
          ? (widget.currentPoints / widget.targetPoints).clamp(0.0, 1.0)
          : 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(DailyProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPoints != widget.currentPoints ||
        oldWidget.targetPoints != widget.targetPoints) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ringColor = widget.ringColor ?? KibblyTheme.accentGreen;
    final bgColor = widget.backgroundColor ?? ringColor.withOpacity(0.15);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: _progress * _animation.value,
              strokeWidth: widget.strokeWidth,
              ringColor: ringColor,
              backgroundColor: bgColor,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.currentPoints}',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: widget.size * 0.22,
                      fontWeight: FontWeight.w800,
                      color: ringColor,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'pts',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: widget.size * 0.13,
                      fontWeight: FontWeight.w600,
                      color: KibblyTheme.textSecondary,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color ringColor;
  final Color backgroundColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.ringColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background ring
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..shader = SweepGradient(
          startAngle: -pi / 2,
          endAngle: 3 * pi / 2,
          colors: [ringColor.withOpacity(0.6), ringColor],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
