import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/member.dart';
import '../utils/theme.dart';
import 'daily_progress_ring.dart';

/// Player Heads-Up Display — the top section of the Home Dashboard.
/// Shows avatar, name, title, XP bar, streak, weekly progress, and wallet.
/// Styled with a dark gradient background like a game HUD.
class PlayerHud extends StatefulWidget {
  final Member member;
  final int todayPoints;
  final int dailyTarget;

  const PlayerHud({
    super.key,
    required this.member,
    this.todayPoints = 0,
    this.dailyTarget = 50,
  });

  @override
  State<PlayerHud> createState() => _PlayerHudState();
}

class _PlayerHudState extends State<PlayerHud>
    with SingleTickerProviderStateMixin {
  late AnimationController _xpController;
  late Animation<double> _xpAnimation;

  @override
  void initState() {
    super.initState();
    _xpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _xpAnimation = CurvedAnimation(
      parent: _xpController,
      curve: Curves.easeOutCubic,
    );
    _xpController.forward();
  }

  @override
  void dispose() {
    _xpController.dispose();
    super.dispose();
  }

  double get _xpProgress {
    final m = widget.member;
    final currentLevelXp = Member.xpForLevel(m.level);
    final nextLevelXp = Member.xpForLevel(m.level + 1);
    final range = nextLevelXp - currentLevelXp;
    if (range <= 0) return 1.0;
    return ((m.totalXp - currentLevelXp) / range).clamp(0.0, 1.0);
  }

  int get _xpIntoLevel {
    final m = widget.member;
    return m.totalXp - Member.xpForLevel(m.level);
  }

  int get _xpNeededForLevel {
    final m = widget.member;
    return Member.xpForLevel(m.level + 1) - Member.xpForLevel(m.level);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.member;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2D1B69), // Deep purple
            Color(0xFF4A42DB), // Primary dark
            Color(0xFF6C63FF), // Primary
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              // ─── Top row: Avatar + Info + Progress Ring ───
              Row(
                children: [
                  // Avatar with level badge
                  _buildAvatar(m),
                  const SizedBox(width: 14),
                  // Name + Title
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.displayName,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(
                              KibblyTheme.radiusFull,
                            ),
                          ),
                          child: Text(
                            m.levelTitle,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: KibblyTheme.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Daily progress ring
                  DailyProgressRing(
                    currentPoints: widget.todayPoints,
                    targetPoints: widget.dailyTarget,
                    size: 60,
                    strokeWidth: 5,
                    ringColor: KibblyTheme.accent,
                    backgroundColor: Colors.white.withOpacity(0.15),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ─── XP Progress Bar ─────────────────────────
              _buildXpBar(m),
              const SizedBox(height: 14),

              // ─── Stats row: Streak + Wallet ──────────────
              Row(
                children: [
                  // Streak
                  _buildStatChip(
                    icon: '🔥',
                    label: '${m.currentStreak} day streak',
                    color: KibblyTheme.secondary,
                  ),
                  const SizedBox(width: 10),
                  // Wallet
                  _buildStatChip(
                    icon: '🪙',
                    label: '${m.walletBalance}',
                    color: KibblyTheme.accent,
                  ),
                  const Spacer(),
                  // Weekly points
                  _buildStatChip(
                    icon: '📊',
                    label: '${m.weeklyPoints} this week',
                    color: KibblyTheme.accentBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(Member m) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Avatar circle with gradient ring
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [KibblyTheme.accent, KibblyTheme.accentGreen],
            ),
            boxShadow: [
              BoxShadow(
                color: KibblyTheme.accent.withOpacity(0.4),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          padding: const EdgeInsets.all(3),
          child: CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF2D1B69),
            backgroundImage:
                m.avatarUrl != null ? NetworkImage(m.avatarUrl!) : null,
            child: m.avatarUrl == null
                ? Text(
                    m.displayName.isNotEmpty
                        ? m.displayName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
        ),
        // Level badge
        Positioned(
          bottom: -4,
          right: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: KibblyTheme.accent,
              borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
              border: Border.all(
                color: const Color(0xFF2D1B69),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: KibblyTheme.accent.withOpacity(0.5),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Text(
              'Lv${m.level}',
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B69),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildXpBar(Member m) {
    return AnimatedBuilder(
      animation: _xpAnimation,
      builder: (context, child) {
        final animatedProgress = _xpProgress * _xpAnimation.value;
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Level ${m.level}',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                Text(
                  '$_xpIntoLevel / $_xpNeededForLevel XP',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  Container(
                    height: 14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: animatedProgress.clamp(0.0, 1.0),
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            KibblyTheme.accent,
                            KibblyTheme.accentGreen,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: KibblyTheme.accent.withOpacity(0.5),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Shimmer highlight
                  FractionallySizedBox(
                    widthFactor: animatedProgress.clamp(0.0, 1.0),
                    child: Container(
                      height: 7,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(0.3),
                            Colors.transparent,
                          ],
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatChip({
    required String icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}
