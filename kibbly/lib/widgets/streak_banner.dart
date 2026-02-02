import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../utils/theme.dart';

/// Type of streak/bonus banner to display
enum StreakBannerType {
  firstQuestBonus,  // No tasks done today
  streakProgress,   // Approaching milestone
  streakMilestone,  // Hit a milestone (5, 10, etc.)
}

/// Animated banner for streak notifications and daily bonus prompts.
/// Gradient background, emoji animations, dismissable.
class StreakBanner extends StatefulWidget {
  final StreakBannerType type;
  final int currentStreak;
  final VoidCallback? onDismiss;

  const StreakBanner({
    super.key,
    required this.type,
    this.currentStreak = 0,
    this.onDismiss,
  });

  @override
  State<StreakBanner> createState() => _StreakBannerState();
}

class _StreakBannerState extends State<StreakBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: child,
        );
      },
      child: _buildBanner(),
    );
  }

  Widget _buildBanner() {
    final (gradient, emoji, title, subtitle) = _bannerContent();

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: KibblyTheme.spacingMd,
        vertical: KibblyTheme.spacingSm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onDismiss,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Animated emoji
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.onDismiss != null)
                  Icon(
                    Icons.close_rounded,
                    color: Colors.white.withOpacity(0.6),
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (List<Color>, String, String, String?) _bannerContent() {
    switch (widget.type) {
      case StreakBannerType.firstQuestBonus:
        return (
          [const Color(0xFFFF9F43), const Color(0xFFFFD93D)],
          '🌟',
          'First quest bonus!',
          '+1 pt for your first task today',
        );

      case StreakBannerType.streakProgress:
        final daysToFive = 5 - widget.currentStreak;
        return (
          [const Color(0xFFFF6B6B), const Color(0xFFFF9F43)],
          '🔥',
          '${widget.currentStreak}-day streak!',
          daysToFive > 0
              ? '$daysToFive more day${daysToFive > 1 ? 's' : ''} for +10 bonus!'
              : 'Keep the fire going!',
        );

      case StreakBannerType.streakMilestone:
        return (
          [const Color(0xFF6C63FF), const Color(0xFF4ECDC4)],
          '🏆',
          '${widget.currentStreak}-day streak milestone!',
          '+10 bonus points earned! You\'re on fire!',
        );
    }
  }
}
