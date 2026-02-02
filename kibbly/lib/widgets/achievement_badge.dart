import 'package:flutter/material.dart';
import '../models/achievement.dart';
import '../utils/theme.dart';

/// Displays an achievement as a badge icon
class AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final double size;

  const AchievementBadge({
    super.key,
    required this.achievement,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.isUnlocked;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: unlocked
                ? KibblyTheme.accent.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: unlocked ? KibblyTheme.accent : Colors.grey.shade300,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              achievement.icon,
              style: TextStyle(
                fontSize: size * 0.45,
                color: unlocked ? null : Colors.grey,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: size + 16,
          child: Text(
            achievement.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: unlocked ? KibblyTheme.textPrimary : KibblyTheme.textLight,
            ),
          ),
        ),
      ],
    );
  }
}
