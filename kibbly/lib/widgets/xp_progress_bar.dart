import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// A colorful progress bar for XP / weekly target
class XpProgressBar extends StatelessWidget {
  final double progress; // 0.0 - 1.0
  final String? label;
  final Color? color;
  final double height;

  const XpProgressBar({
    super.key,
    required this.progress,
    this.label,
    this.color,
    this.height = 12,
  });

  @override
  Widget build(BuildContext context) {
    final barColor = color ?? KibblyTheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: Stack(
            children: [
              Container(
                height: height,
                width: double.infinity,
                color: barColor.withOpacity(0.15),
              ),
              FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [barColor, barColor.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
