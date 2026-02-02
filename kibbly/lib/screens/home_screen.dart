import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';
import '../widgets/player_hud.dart';
import '../widgets/quest_card.dart';
import '../widgets/streak_banner.dart';

/// Home Dashboard — the GAME-style daily quest board.
/// Feels like opening Clash Royale, not a todo app.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _bannerDismissed = false;

  @override
  Widget build(BuildContext context) {
    final memberAsync = ref.watch(effectiveMemberProvider);
    final tasksAsync = ref.watch(todayTasksProvider);
    final membersAsync = ref.watch(familyMembersProvider);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: memberAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: KibblyTheme.primary),
        ),
        error: (e, _) => Center(
          child: Text('${AppStrings.of(context).somethingWentWrong}\n$e',
              textAlign: TextAlign.center),
        ),
        data: (member) {
          if (member == null) {
            return Center(
              child: Text(AppStrings.of(context).noMemberProfileFound),
            );
          }
          return _buildDashboard(context, member, tasksAsync, membersAsync);
        },
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    Member member,
    AsyncValue<List<Task>> tasksAsync,
    AsyncValue<List<Member>> membersAsync,
  ) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ─── Player HUD (fixed header) ─────────────────────
        SliverToBoxAdapter(
          child: PlayerHud(
            member: member,
            todayPoints: _calculateTodayPoints(tasksAsync, member),
            dailyTarget: _dailyTarget(member),
          ),
        ),

        // ─── Streak / Bonus Banner ─────────────────────────
        if (!_bannerDismissed)
          SliverToBoxAdapter(
            child: _buildStreakBanner(member, tasksAsync),
          ),

        // ─── Daily Quest Board ─────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Text(
                  AppStrings.of(context).dailyQuests,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: KibblyTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                tasksAsync.whenOrNull(
                  data: (tasks) {
                    final completed = tasks
                        .where((t) => t.isCompleted)
                        .length;
                    return Text(
                      '$completed/${tasks.length}',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: completed == tasks.length
                            ? KibblyTheme.accentGreen
                            : KibblyTheme.textSecondary,
                      ),
                    );
                  },
                ) ?? const SizedBox.shrink(),
              ],
            ),
          ),
        ),

        // ─── Quest sections by time slot ───────────────────
        ...tasksAsync.when(
          loading: () => [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(
                    color: KibblyTheme.primary,
                  ),
                ),
              ),
            ),
          ],
          error: (e, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Center(child: Text('Error loading quests: $e')),
              ),
            ),
          ],
          data: (tasks) => _buildQuestSections(tasks, member),
        ),

        // ─── Family Mini-Leaderboard ───────────────────────
        SliverToBoxAdapter(
          child: _buildMiniLeaderboard(membersAsync, member),
        ),

        // Bottom padding
        const SliverToBoxAdapter(
          child: SizedBox(height: 20),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // STREAK BANNER
  // ═══════════════════════════════════════════════════════════

  Widget _buildStreakBanner(Member member, AsyncValue<List<Task>> tasksAsync) {
    final completedToday = tasksAsync.whenOrNull(
      data: (tasks) => tasks.any((t) =>
          t.isCompleted &&
          t.claimedById == member.userId &&
          t.completedAt != null &&
          _isToday(t.completedAt!)),
    ) ?? false;

    // First quest bonus
    if (!completedToday) {
      return StreakBanner(
        type: StreakBannerType.firstQuestBonus,
        onDismiss: () => setState(() => _bannerDismissed = true),
      );
    }

    // Streak progress
    if (member.currentStreak > 0 && member.currentStreak < 5) {
      return StreakBanner(
        type: StreakBannerType.streakProgress,
        currentStreak: member.currentStreak,
        onDismiss: () => setState(() => _bannerDismissed = true),
      );
    }

    // Streak milestone
    if (member.currentStreak > 0 && member.currentStreak % 5 == 0) {
      return StreakBanner(
        type: StreakBannerType.streakMilestone,
        currentStreak: member.currentStreak,
        onDismiss: () => setState(() => _bannerDismissed = true),
      );
    }

    return const SizedBox.shrink();
  }

  // ═══════════════════════════════════════════════════════════
  // QUEST SECTIONS
  // ═══════════════════════════════════════════════════════════

  List<Widget> _buildQuestSections(List<Task> tasks, Member member) {
    final s = AppStrings.of(context);
    final sections = <(String, String, TaskTimeSlot)>[
      ('🌅', s.morningQuests, TaskTimeSlot.morning),
      ('☀️', s.afternoonQuests, TaskTimeSlot.afternoon),
      ('🌙', s.eveningQuests, TaskTimeSlot.evening),
      ('🕐', s.anytimeQuests, TaskTimeSlot.anytime),
    ];

    final widgets = <Widget>[];

    for (final (emoji, label, slot) in sections) {
      final sectionTasks = tasks
          .where((t) => t.timeSlot == slot)
          .toList()
        // Sort: available first, then claimed by me, then others, completed last
        ..sort((a, b) {
          int order(Task t) {
            if (t.isCompleted) return 4;
            if (t.claimedById == member.userId) return 1;
            if (t.isClaimed) return 3;
            return 0; // available
          }
          return order(a).compareTo(order(b));
        });

      if (sectionTasks.isEmpty) continue;

      // Section header
      widgets.add(
        SliverToBoxAdapter(
          child: _buildSectionHeader(emoji, label, sectionTasks),
        ),
      );

      // Check if all completed
      final allComplete = sectionTasks.every((t) => t.isCompleted);
      if (allComplete) {
        widgets.add(
          SliverToBoxAdapter(
            child: _buildAllCompleteCard(),
          ),
        );
      } else {
        // Quest cards
        widgets.add(
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final task = sectionTasks[index];
                return QuestCard(
                  task: task,
                  currentUserId: member.userId,
                  onTap: () => context.push('/tasks/${task.id}'),
                  onClaim: () => _claimTask(task, member),
                  onComplete: () => _completeTask(task, member),
                );
              },
              childCount: sectionTasks.length,
            ),
          ),
        );
      }
    }

    // Empty state if no tasks at all
    if (widgets.isEmpty) {
      widgets.add(
        SliverToBoxAdapter(
          child: _buildEmptyState(),
        ),
      );
    }

    return widgets;
  }

  Widget _buildSectionHeader(
    String emoji,
    String label,
    List<Task> sectionTasks,
  ) {
    final completed = sectionTasks.where((t) => t.isCompleted).length;
    final total = sectionTasks.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: completed == total
                  ? KibblyTheme.accentGreen.withOpacity(0.15)
                  : KibblyTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
            ),
            child: Text(
              '$completed/$total',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: completed == total
                    ? KibblyTheme.accentGreen
                    : KibblyTheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllCompleteCard() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: KibblyTheme.spacingMd,
        vertical: 5,
      ),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: KibblyTheme.accentGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(
          color: KibblyTheme.accentGreen.withOpacity(0.2),
        ),
      ),
      child: Center(
        child: Text(
          AppStrings.of(context).allQuestsComplete,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: KibblyTheme.accentGreen,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.all(KibblyTheme.spacingLg),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: KibblyTheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusXl),
      ),
      child: Column(
        children: [
          const Text('🏰', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            AppStrings.of(context).noQuestsToday,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.of(context).noQuestsSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: KibblyTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // MINI LEADERBOARD
  // ═══════════════════════════════════════════════════════════

  Widget _buildMiniLeaderboard(
    AsyncValue<List<Member>> membersAsync,
    Member currentMember,
  ) {
    return membersAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (members) {
        if (members.isEmpty) return const SizedBox.shrink();

        // Sort by weekly points descending
        final sorted = [...members]
          ..sort((a, b) => b.weeklyPoints.compareTo(a.weeklyPoints));
        final top3 = sorted.take(3).toList();

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
            children: [
              Row(
                children: [
                  Text(
                    AppStrings.of(context).familyLeaderboard,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: KibblyTheme.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.leaderboard),
                    child: Text(
                      AppStrings.of(context).viewAll,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: KibblyTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(top3.length, (i) {
                  final m = top3[i];
                  final isMe = m.userId == currentMember.userId;
                  final medals = ['🥇', '🥈', '🥉'];
                  return _buildLeaderboardEntry(
                    m,
                    medals[i],
                    isMe,
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLeaderboardEntry(Member m, String medal, bool isMe) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: isMe
                    ? Border.all(color: KibblyTheme.accent, width: 2.5)
                    : null,
                boxShadow: isMe
                    ? [
                        BoxShadow(
                          color: KibblyTheme.accent.withOpacity(0.3),
                          blurRadius: 8,
                        ),
                      ]
                    : [],
              ),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: KibblyTheme.primaryLight.withOpacity(0.2),
                backgroundImage:
                    m.avatarUrl != null ? NetworkImage(m.avatarUrl!) : null,
                child: m.avatarUrl == null
                    ? Text(
                        m.displayName.isNotEmpty
                            ? m.displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: KibblyTheme.primary,
                        ),
                      )
                    : null,
              ),
            ),
            Positioned(
              top: -6,
              right: -6,
              child: Text(medal, style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          m.displayName.length > 8
              ? '${m.displayName.substring(0, 8)}…'
              : m.displayName,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12,
            fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
            color: isMe ? KibblyTheme.primary : KibblyTheme.textPrimary,
          ),
        ),
        Text(
          '${m.weeklyPoints} pts',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: KibblyTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════

  int _calculateTodayPoints(AsyncValue<List<Task>> tasksAsync, Member member) {
    return tasksAsync.whenOrNull(
      data: (tasks) {
        return tasks
            .where((t) =>
                t.isCompleted &&
                t.claimedById == member.userId &&
                t.completedAt != null &&
                _isToday(t.completedAt!))
            .fold<int>(0, (sum, t) => sum + t.points);
      },
    ) ?? 0;
  }

  int _dailyTarget(Member member) {
    // Weekly target / 7, minimum 30
    return (member.weeklyPoints > 0)
        ? ((member.weeklyPoints * 1.2) / 7).round().clamp(30, 200)
        : 50;
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Future<void> _claimTask(Task task, Member member) async {
    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.updateTask(task.id, {
        'claimedById': member.userId,
        'status': TaskStatus.claimed.name,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to claim quest: $e'),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _completeTask(Task task, Member member) async {
    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      final now = DateTime.now();
      await firestoreService.updateTask(task.id, {
        'status': TaskStatus.approved.name,
        'completedAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Text('🎉 Quest complete! '),
                Text(
                  '+${task.points} pts',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            backgroundColor: KibblyTheme.accentGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to complete quest: $e'),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    }
  }
}
