import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';

/// Battle Report 📊 — weekly stats with per-member breakdown.
class WeeklyReportScreen extends ConsumerStatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  ConsumerState<WeeklyReportScreen> createState() =>
      _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends ConsumerState<WeeklyReportScreen> {
  int _weekOffset = 0; // 0 = current week, -1 = last week, etc.

  DateTime get _weekStart {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    ).add(Duration(days: _weekOffset * 7));
  }

  DateTime get _weekEnd => _weekStart.add(const Duration(days: 6));

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(familyMembersProvider);
    final tasksAsync = ref.watch(familyTasksProvider);
    final familyAsync = ref.watch(currentFamilyProvider);
    final currentMemberAsync = ref.watch(currentMemberProvider);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Header ──────────────────────────────────────
          _buildHeader(),

          // ─── Week Selector ───────────────────────────────
          SliverToBoxAdapter(child: _buildWeekSelector()),

          // ─── Content ─────────────────────────────────────
          membersAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(60),
                child: Center(
                  child: CircularProgressIndicator(
                    color: KibblyTheme.primary,
                  ),
                ),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Center(child: Text('${AppStrings.of(context).error}: $e')),
            ),
            data: (members) {
              final tasks = tasksAsync.valueOrNull ?? [];
              final family = familyAsync.valueOrNull;
              final currentMember = currentMemberAsync.valueOrNull;

              // Filter tasks for this week
              final weekTasks = tasks.where((t) {
                if (t.completedAt == null) return false;
                return t.completedAt!.isAfter(
                      _weekStart.subtract(const Duration(seconds: 1)),
                    ) &&
                    t.completedAt!.isBefore(
                      _weekEnd.add(const Duration(days: 1)),
                    );
              }).toList();

              return SliverList(
                delegate: SliverChildListDelegate([
                  // Family overview
                  _buildFamilyOverview(weekTasks, members),

                  // Top performer
                  _buildTopPerformer(weekTasks, members),

                  // Per-member breakdown
                  _buildMemberBreakdown(
                    weekTasks,
                    members,
                    family,
                    currentMember,
                  ),

                  // Category breakdown
                  _buildCategoryBreakdown(weekTasks),

                  // Daily breakdown
                  _buildDailyBreakdown(weekTasks),

                  // Share button
                  _buildShareButton(),

                  const SizedBox(height: 40),
                ]),
              );
            },
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HEADER
  // ═══════════════════════════════════════════════════════════

  Widget _buildHeader() {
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
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(
                        KibblyTheme.radiusMd,
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  AppStrings.of(context).battleReport,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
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
  // WEEK SELECTOR
  // ═══════════════════════════════════════════════════════════

  Widget _buildWeekSelector() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => setState(() => _weekOffset--),
            icon: const Icon(Icons.chevron_left_rounded),
            color: KibblyTheme.primary,
          ),
          Text(
            _weekOffset == 0
                ? 'This Week'
                : _weekOffset == -1
                    ? 'Last Week'
                    : '${_formatShortDate(_weekStart)} – ${_formatShortDate(_weekEnd)}',
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          IconButton(
            onPressed: _weekOffset < 0
                ? () => setState(() => _weekOffset++)
                : null,
            icon: const Icon(Icons.chevron_right_rounded),
            color: _weekOffset < 0
                ? KibblyTheme.primary
                : KibblyTheme.textLight,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // FAMILY OVERVIEW
  // ═══════════════════════════════════════════════════════════

  Widget _buildFamilyOverview(List<Task> weekTasks, List<Member> members) {
    final totalCompleted = weekTasks.length;
    final totalPoints = weekTasks.fold<int>(0, (sum, t) => sum + t.points);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            KibblyTheme.primary.withOpacity(0.08),
            KibblyTheme.accentBlue.withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(
          color: KibblyTheme.primary.withOpacity(0.12),
        ),
      ),
      child: Column(
        children: [
          const Text(
            '🏰 Family Overview',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatColumn(
                '⚔️',
                '$totalCompleted',
                'Quests Done',
                KibblyTheme.primary,
              ),
              Container(
                width: 1,
                height: 40,
                color: KibblyTheme.divider,
              ),
              _buildStatColumn(
                '🪙',
                '$totalPoints',
                'Points Earned',
                KibblyTheme.accent,
              ),
              Container(
                width: 1,
                height: 40,
                color: KibblyTheme.divider,
              ),
              _buildStatColumn(
                '👥',
                '${members.length}',
                'Active Members',
                KibblyTheme.accentBlue,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(
    String emoji,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 11,
            color: KibblyTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // TOP PERFORMER
  // ═══════════════════════════════════════════════════════════

  Widget _buildTopPerformer(List<Task> weekTasks, List<Member> members) {
    if (weekTasks.isEmpty || members.isEmpty) return const SizedBox.shrink();

    // Calculate points per member
    final memberPoints = <String, int>{};
    for (final task in weekTasks) {
      if (task.claimedById != null) {
        memberPoints[task.claimedById!] =
            (memberPoints[task.claimedById!] ?? 0) + task.points;
      }
    }

    if (memberPoints.isEmpty) return const SizedBox.shrink();

    final topId = memberPoints.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
    final topMember =
        members.where((m) => m.userId == topId).firstOrNull;
    final topPoints = memberPoints[topId] ?? 0;

    if (topMember == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF8E1),
            Color(0xFFFFECB3),
          ],
        ),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(
          color: const Color(0xFFFFD54F).withOpacity(0.5),
        ),
      ),
      child: Row(
        children: [
          // Crown + Avatar
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: KibblyTheme.primaryLight.withOpacity(0.2),
                backgroundImage: topMember.avatarUrl != null
                    ? NetworkImage(topMember.avatarUrl!)
                    : null,
                child: topMember.avatarUrl == null
                    ? Text(
                        topMember.displayName.isNotEmpty
                            ? topMember.displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: KibblyTheme.primary,
                        ),
                      )
                    : null,
              ),
              const Positioned(
                top: -12,
                left: 0,
                right: 0,
                child: Center(
                  child: Text('👑', style: TextStyle(fontSize: 20)),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '⭐ Top Performer',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB8860B),
                  ),
                ),
                Text(
                  topMember.displayName,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: KibblyTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD54F).withOpacity(0.4),
              borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🪙', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  '$topPoints pts',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF5D4037),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // MEMBER BREAKDOWN
  // ═══════════════════════════════════════════════════════════

  Widget _buildMemberBreakdown(
    List<Task> weekTasks,
    List<Member> members,
    Family? family,
    Member? currentMember,
  ) {
    // Calculate per-member stats
    final memberStats = <String, _MemberWeekStats>{};
    for (final m in members) {
      final myTasks =
          weekTasks.where((t) => t.claimedById == m.userId).toList();
      final points = myTasks.fold<int>(0, (sum, t) => sum + t.points);
      final target = family?.weeklyTargets[m.id] ?? 100;
      memberStats[m.userId] = _MemberWeekStats(
        tasksCompleted: myTasks.length,
        pointsEarned: points,
        target: target,
        streak: m.currentStreak,
      );
    }

    // Sort by points
    final sorted = [...members]
      ..sort((a, b) {
        final pa = memberStats[a.userId]?.pointsEarned ?? 0;
        final pb = memberStats[b.userId]?.pointsEarned ?? 0;
        return pb.compareTo(pa);
      });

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
          const Text(
            '👥 Member Breakdown',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...sorted.map((m) {
            final stats = memberStats[m.userId]!;
            final isMe = m.userId == currentMember?.userId;
            final progress = stats.target > 0
                ? (stats.pointsEarned / stats.target).clamp(0.0, 1.0)
                : 0.0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Avatar
                      CircleAvatar(
                        radius: 18,
                        backgroundColor:
                            KibblyTheme.primaryLight.withOpacity(0.2),
                        backgroundImage: m.avatarUrl != null
                            ? NetworkImage(m.avatarUrl!)
                            : null,
                        child: m.avatarUrl == null
                            ? Text(
                                m.displayName.isNotEmpty
                                    ? m.displayName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: KibblyTheme.primary,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    m.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 14,
                                      fontWeight: isMe
                                          ? FontWeight.w800
                                          : FontWeight.w700,
                                      color: isMe
                                          ? KibblyTheme.primary
                                          : KibblyTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                if (stats.streak > 0) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    '🔥${stats.streak}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              '${stats.tasksCompleted} quests · ${stats.pointsEarned}/${stats.target} pts',
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 11,
                                color: KibblyTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Points
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: KibblyTheme.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(
                            KibblyTheme.radiusFull,
                          ),
                        ),
                        child: Text(
                          '🪙 ${stats.pointsEarned}',
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: KibblyTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: KibblyTheme.divider.withOpacity(0.5),
                      valueColor: AlwaysStoppedAnimation(
                        progress >= 1.0
                            ? KibblyTheme.accentGreen
                            : KibblyTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // CATEGORY BREAKDOWN
  // ═══════════════════════════════════════════════════════════

  Widget _buildCategoryBreakdown(List<Task> weekTasks) {
    final catCount = <TaskCategory, int>{};
    for (final task in weekTasks) {
      catCount[task.category] = (catCount[task.category] ?? 0) + 1;
    }

    if (catCount.isEmpty) return const SizedBox.shrink();

    final sorted = catCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCount = sorted.first.value;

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
          const Text(
            '🏷️ Category Breakdown',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...sorted.map((entry) {
            final emoji =
                AppConstants.categoryEmojis[entry.key.name] ?? '🏠';
            final label = entry.key.name[0].toUpperCase() +
                entry.key.name.substring(1);
            final color =
                KibblyTheme.categoryColors[entry.key.name] ??
                    KibblyTheme.textLight;
            final progress = entry.value / maxCount;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 72,
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: KibblyTheme.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        KibblyTheme.radiusFull,
                      ),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: KibblyTheme.divider.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${entry.value}',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: KibblyTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // DAILY BREAKDOWN
  // ═══════════════════════════════════════════════════════════

  Widget _buildDailyBreakdown(List<Task> weekTasks) {
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayCounts = List.filled(7, 0);

    for (final task in weekTasks) {
      if (task.completedAt != null) {
        final dayIdx = task.completedAt!.weekday - 1; // 0-indexed Mon-Sun
        if (dayIdx >= 0 && dayIdx < 7) {
          dayCounts[dayIdx]++;
        }
      }
    }

    final maxCount = dayCounts.reduce((a, b) => a > b ? a : b);
    const maxHeight = 80.0;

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
          const Text(
            '📅 Daily Breakdown',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final count = dayCounts[i];
              final height = maxCount > 0
                  ? (count / maxCount * maxHeight).clamp(4.0, maxHeight)
                  : 4.0;
              final isToday = DateTime.now().weekday - 1 == i &&
                  _weekOffset == 0;

              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '$count',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: count > 0
                          ? KibblyTheme.primary
                          : KibblyTheme.textLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 28,
                    height: height,
                    decoration: BoxDecoration(
                      gradient: count > 0
                          ? const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                KibblyTheme.primary,
                                KibblyTheme.primaryLight,
                              ],
                            )
                          : null,
                      color: count > 0 ? null : KibblyTheme.divider,
                      borderRadius: BorderRadius.circular(6),
                      border: isToday
                          ? Border.all(
                              color: KibblyTheme.accent,
                              width: 2,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dayLabels[i],
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11,
                      fontWeight:
                          isToday ? FontWeight.w800 : FontWeight.w600,
                      color: isToday
                          ? KibblyTheme.primary
                          : KibblyTheme.textSecondary,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // SHARE BUTTON
  // ═══════════════════════════════════════════════════════════

  Widget _buildShareButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: OutlinedButton.icon(
        onPressed: () {
          final family = ref.read(currentFamilyProvider).valueOrNull;
          final members = ref.read(familyMembersProvider).valueOrNull ?? [];
          final tasks = ref.read(familyTasksProvider).valueOrNull ?? [];

          // Filter tasks for this week
          final weekTasks = tasks.where((t) {
            if (t.completedAt == null) return false;
            return t.completedAt!.isAfter(
                  _weekStart.subtract(const Duration(seconds: 1)),
                ) &&
                t.completedAt!.isBefore(
                  _weekEnd.add(const Duration(days: 1)),
                );
          }).toList();

          final totalPoints = weekTasks.fold<int>(
            0,
            (sum, t) => sum + t.points,
          );

          final buffer = StringBuffer();
          buffer.writeln('📊 ${family?.name ?? 'Family'} Weekly Report');
          buffer.writeln('${_formatShortDate(_weekStart)} – ${_formatShortDate(_weekEnd)}');
          buffer.writeln('');
          buffer.writeln('✅ Tasks completed: ${weekTasks.length}');
          buffer.writeln('⚡ Total points: $totalPoints');
          buffer.writeln('');

          for (final m in members) {
            final memberTasks = weekTasks
                .where((t) => t.claimedById == m.userId)
                .length;
            final memberPoints = weekTasks
                .where((t) => t.claimedById == m.userId)
                .fold<int>(0, (sum, t) => sum + t.points);
            buffer.writeln('${m.displayName}: $memberTasks tasks, $memberPoints pts');
          }

          buffer.writeln('');
          buffer.writeln('Powered by Kibbly 🎮');

          Share.share(buffer.toString());
        },
        icon: const Icon(Icons.share_rounded, size: 18),
        label: Text(AppStrings.of(context).shareReport),
        style: OutlinedButton.styleFrom(
          foregroundColor: KibblyTheme.primary,
          side: const BorderSide(color: KibblyTheme.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          minimumSize: const Size(double.infinity, 48),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════

  String _formatShortDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

class _MemberWeekStats {
  final int tasksCompleted;
  final int pointsEarned;
  final int target;
  final int streak;

  _MemberWeekStats({
    required this.tasksCompleted,
    required this.pointsEarned,
    required this.target,
    required this.streak,
  });
}
