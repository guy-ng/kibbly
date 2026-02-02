import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../widgets/achievement_badge.dart';
import '../widgets/xp_progress_bar.dart';

/// Hero Profile — game character sheet with stats, achievements, and activity.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberAsync = ref.watch(effectiveMemberProvider);
    final tasksAsync = ref.watch(familyTasksProvider);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: memberAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: KibblyTheme.primary),
        ),
        error: (e, _) => Center(child: Text('${AppStrings.of(context).error}: $e')),
        data: (member) {
          if (member == null) {
            return Center(child: Text(AppStrings.of(context).noMemberProfileFound));
          }
          return _ProfileBody(
            member: member,
            tasksAsync: tasksAsync,
          );
        },
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  final Member member;
  final AsyncValue<List<Task>> tasksAsync;

  const _ProfileBody({
    required this.member,
    required this.tasksAsync,
  });

  double get _xpProgress {
    final currentLevelXp = Member.xpForLevel(member.level);
    final nextLevelXp = Member.xpForLevel(member.level + 1);
    final range = nextLevelXp - currentLevelXp;
    if (range <= 0) return 1.0;
    return ((member.totalXp - currentLevelXp) / range).clamp(0.0, 1.0);
  }

  int get _xpIntoLevel => member.totalXp - Member.xpForLevel(member.level);
  int get _xpNeeded =>
      Member.xpForLevel(member.level + 1) - Member.xpForLevel(member.level);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ─── Hero Header ──────────────────────────────────
        _buildHeroHeader(context, ref),

        // ─── XP Progress ──────────────────────────────────
        SliverToBoxAdapter(child: _buildXpSection(context)),

        // ─── Stats Grid ───────────────────────────────────
        SliverToBoxAdapter(child: _buildStatsGrid(context, ref)),

        // ─── Off Days Quick Access ────────────────────────
        SliverToBoxAdapter(child: _buildOffDaysTile(context)),

        // ─── Weekly Stats Placeholder ─────────────────────
        SliverToBoxAdapter(child: _buildWeeklyStatsChart(context)),

        // ─── Tip History ──────────────────────────────────
        SliverToBoxAdapter(child: _buildTipHistory(context, ref)),

        // ─── Achievement Showcase ─────────────────────────
        SliverToBoxAdapter(child: _buildAchievements(context)),

        // ─── Recent Activity ──────────────────────────────
        SliverToBoxAdapter(child: _buildRecentActivity(context)),

        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HERO HEADER
  // ═══════════════════════════════════════════════════════════

  Widget _buildHeroHeader(BuildContext context, WidgetRef ref) {
    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2D1B69),
              Color(0xFF4A42DB),
              Color(0xFF6C63FF),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              children: [
                // Title row
                Row(
                  children: [
                    Text(
                      AppStrings.of(context).heroProfile,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () async {
                        final controller = TextEditingController(
                          text: member.displayName,
                        );
                        final result = await showDialog<String>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                KibblyTheme.radiusLg,
                              ),
                            ),
                            title: Text(
                              AppStrings.of(context).heroProfile,
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            content: TextField(
                              controller: controller,
                              autofocus: true,
                              decoration: const InputDecoration(
                                labelText: 'Display Name',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(AppStrings.of(context).cancel),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(
                                  ctx,
                                  controller.text.trim(),
                                ),
                                child: Text(AppStrings.of(context).save),
                              ),
                            ],
                          ),
                        );
                        if (result != null && result.isNotEmpty) {
                          final firestore = ref.read(firestoreServiceProvider);
                          final authService = ref.read(authServiceProvider);
                          // Update member record
                          await firestore.updateMember(
                            member.id,
                            {'displayName': result},
                          );
                          // Update user profile
                          final profile =
                              ref.read(userProfileProvider).valueOrNull;
                          if (profile != null) {
                            await firestore.createUserProfile(
                              profile.copyWith(displayName: result),
                            );
                          }
                          // Update Firebase Auth display name
                          await authService.updateDisplayName(result);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(
                            KibblyTheme.radiusMd,
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Avatar with level ring
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [KibblyTheme.accent, KibblyTheme.accentGreen],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: KibblyTheme.accent.withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: const Color(0xFF2D1B69),
                        backgroundImage: member.avatarUrl != null
                            ? NetworkImage(member.avatarUrl!)
                            : null,
                        child: member.avatarUrl == null
                            ? Text(
                                member.displayName.isNotEmpty
                                    ? member.displayName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                    ),
                    // Level badge
                    Positioned(
                      bottom: -6,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: KibblyTheme.accent,
                            borderRadius: BorderRadius.circular(
                              KibblyTheme.radiusFull,
                            ),
                            border: Border.all(
                              color: const Color(0xFF2D1B69),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: KibblyTheme.accent.withOpacity(0.5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Text(
                            'Lv ${member.level}',
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2D1B69),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Name
                Text(
                  member.displayName,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                // Title
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                  ),
                  child: Text(
                    member.levelTitle,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: KibblyTheme.accent,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Member since
                Text(
                  AppStrings.of(context).adventurerSince(_formatMonthYear(member.joinedAt)),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // XP SECTION
  // ═══════════════════════════════════════════════════════════

  Widget _buildXpSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                AppStrings.of(context).experiencePoints,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: KibblyTheme.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${member.totalXp} ${AppStrings.of(context).xpTotal}',
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: KibblyTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Level ${member.level}',
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: KibblyTheme.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '$_xpIntoLevel / $_xpNeeded XP',
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  color: KibblyTheme.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          XpProgressBar(
            progress: _xpProgress,
            color: KibblyTheme.accentGreen,
            height: 14,
          ),
          const SizedBox(height: 6),
          Text(
            'Level ${member.level + 1}: ${AppConstants.levelTitles.length > member.level ? AppConstants.levelTitles[member.level] : 'Unknown'}',
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              color: KibblyTheme.textLight,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // STATS GRID
  // ═══════════════════════════════════════════════════════════

  Widget _buildStatsGrid(BuildContext context, WidgetRef ref) {
    final completedCount = tasksAsync.whenOrNull(
          data: (tasks) => tasks
              .where((t) =>
                  t.isCompleted && t.claimedById == member.userId)
              .length,
        ) ??
        0;

    final achievementsAsync = ref.watch(memberAchievementsProvider);
    final badgeCount = achievementsAsync.whenOrNull(
          data: (achievements) => achievements.length,
        ) ??
        0;

    final s = AppStrings.of(context);
    final stats = [
      ('⚡', s.totalXp, '${member.totalXp}'),
      ('🎖️', s.level, '${member.level}'),
      ('✅', s.questsDone, '$completedCount'),
      ('🔥', s.streak, s.days(member.currentStreak)),
      ('💎', s.bestStreak, s.days(member.longestStreak)),
      ('🏅', s.badges, '$badgeCount'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.of(context).heroStats,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: stats.map((stat) {
              final (emoji, label, value) = stat;
              return _buildStatTile(emoji, label, value);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile(String emoji, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: KibblyTheme.background,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: KibblyTheme.textLight,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // OFF DAYS TILE
  // ═══════════════════════════════════════════════════════════

  Widget _buildOffDaysTile(BuildContext context) {
    final s = AppStrings.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcomingOffDays = member.offDays
        .where((d) => !d.isBefore(today))
        .toList()
      ..sort();
    final isAwayToday = member.isOffDay(now);

    return GestureDetector(
      onTap: () => context.push(AppRoutes.offDays),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
          boxShadow: [
            BoxShadow(
              color: KibblyTheme.primary.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isAwayToday
                    ? KibblyTheme.accent.withOpacity(0.15)
                    : KibblyTheme.primaryLight.withOpacity(0.15),
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              ),
              child: const Center(
                child: Text('🏖️', style: TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.myOffDays,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: KibblyTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isAwayToday
                        ? s.offDaysBanner
                        : upcomingOffDays.isEmpty
                            ? s.noOffDaysSet.split('.').first
                            : '${upcomingOffDays.length} upcoming',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isAwayToday
                          ? KibblyTheme.accent
                          : KibblyTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: KibblyTheme.textLight,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // WEEKLY STATS CHART
  // ═══════════════════════════════════════════════════════════

  Widget _buildWeeklyStatsChart(BuildContext context) {
    // Placeholder bar chart
    final dayLabels = AppStrings.of(context).dayLabelsMedium;
    // Mock data – in production, compute from tasks
    final dayValues = [15, 25, 10, 40, 30, 50, 20];
    final maxVal = dayValues.reduce((a, b) => a > b ? a : b);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.of(context).thisWeek,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final fraction = maxVal > 0 ? dayValues[i] / maxVal : 0.0;
                final isToday = i == DateTime.now().weekday - 1;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${dayValues[i]}',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isToday
                                ? KibblyTheme.primary
                                : KibblyTheme.textLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Flexible(
                          child: FractionallySizedBox(
                            heightFactor: fraction.clamp(0.05, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isToday
                                    ? KibblyTheme.primary
                                    : KibblyTheme.primaryLight.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dayLabels[i],
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 10,
                            fontWeight:
                                isToday ? FontWeight.w800 : FontWeight.w600,
                            color: isToday
                                ? KibblyTheme.primary
                                : KibblyTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // TIP HISTORY
  // ═══════════════════════════════════════════════════════════

  Widget _buildTipHistory(BuildContext context, WidgetRef ref) {
    final tipsAsync = ref.watch(memberTipsProvider);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.of(context).tipHistory,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          tipsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  color: KibblyTheme.primary,
                  strokeWidth: 2,
                ),
              ),
            ),
            error: (_, __) => Text(AppStrings.of(context).couldNotLoadTipHistory),
            data: (tips) {
              final s = AppStrings.of(context);
              if (tips.isEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Column(
                      children: [
                        const Text('🎁', style: TextStyle(fontSize: 32)),
                        const SizedBox(height: 8),
                        Text(
                          s.noTipsYet,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: KibblyTheme.textLight,
                          ),
                        ),
                        Text(
                          s.sendTipFromLeaderboard,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            color: KibblyTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: tips.take(10).map((tip) {
                  final isSent = tip.senderId == member.userId;
                  final otherName = isSent ? tip.receiverName : tip.senderName;
                  final emoji = isSent ? '📤' : '📥';
                  final label = isSent ? s.sentTo(otherName) : s.receivedFrom(otherName);
                  final color = isSent ? KibblyTheme.secondary : KibblyTheme.accentGreen;
                  final sign = isSent ? '-' : '+';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              KibblyTheme.radiusMd,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: KibblyTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _formatRelative(tip.createdAt),
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 11,
                                  color: KibblyTheme.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(
                              KibblyTheme.radiusFull,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🪙',
                                  style: TextStyle(fontSize: 11)),
                              const SizedBox(width: 3),
                              Text(
                                '$sign${tip.amount}',
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ACHIEVEMENTS
  // ═══════════════════════════════════════════════════════════

  Widget _buildAchievements(BuildContext context) {
    final allAchievements = Achievement.starterAchievements;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.of(context).achievementShowcase,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 12,
              crossAxisSpacing: 8,
              childAspectRatio: 0.7,
            ),
            itemCount: allAchievements.length,
            itemBuilder: (context, index) {
              return AchievementBadge(
                achievement: allAchievements[index],
                size: 48,
              );
            },
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // RECENT ACTIVITY
  // ═══════════════════════════════════════════════════════════

  Widget _buildRecentActivity(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.of(context).recentActivity,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          tasksAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  color: KibblyTheme.primary,
                  strokeWidth: 2,
                ),
              ),
            ),
            error: (_, __) => Text(AppStrings.of(context).couldNotLoadActivity),
            data: (tasks) {
              final s = AppStrings.of(context);
              final myCompleted = tasks
                  .where((t) =>
                      t.isCompleted && t.claimedById == member.userId)
                  .toList()
                ..sort((a, b) => (b.completedAt ?? b.updatedAt)
                    .compareTo(a.completedAt ?? a.updatedAt));

              final recent = myCompleted.take(10).toList();

              if (recent.isEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Column(
                      children: [
                        const Text('🗡️', style: TextStyle(fontSize: 32)),
                        const SizedBox(height: 8),
                        Text(
                          s.noQuestsCompletedYet,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: KibblyTheme.textLight,
                          ),
                        ),
                        Text(
                          s.goClaimSomeQuests,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            color: KibblyTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: recent.map((task) {
                  final emoji =
                      AppConstants.categoryEmojis[task.category.name] ?? '🏠';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: KibblyTheme.accentGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              KibblyTheme.radiusMd,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: KibblyTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _formatRelative(
                                  task.completedAt ?? task.updatedAt,
                                ),
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 11,
                                  color: KibblyTheme.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: KibblyTheme.accentGreen.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(
                              KibblyTheme.radiusFull,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🪙',
                                  style: TextStyle(fontSize: 11)),
                              const SizedBox(width: 3),
                              Text(
                                '+${task.points}',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: KibblyTheme.accentGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════

  String _formatMonthYear(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatRelative(DateTime date, [BuildContext? ctx]) {
    final diff = DateTime.now().difference(date);
    if (ctx != null) {
      final s = AppStrings.of(ctx);
      if (diff.inMinutes < 1) return s.justNow;
      if (diff.inMinutes < 60) return s.minutesAgo(diff.inMinutes);
      if (diff.inHours < 24) return s.hoursAgo(diff.inHours);
      if (diff.inDays < 7) return s.daysAgo(diff.inDays);
    } else {
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
    }
    return _formatMonthYear(date);
  }
}
