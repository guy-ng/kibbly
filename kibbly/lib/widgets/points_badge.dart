import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// Displays a points value in a styled badge
class PointsBadge extends StatelessWidget {
  final int points;
  final double fontSize;
  final Color? color;

  const PointsBadge({
    super.key,
    required this.points,
    this.fontSize = 14,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? KibblyTheme.accent).withOpacity(0.2),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('⭐', style: TextStyle(fontSize: fontSize)),
          const SizedBox(width: 4),
          Text(
            '$points pts',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: color ?? KibblyTheme.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
