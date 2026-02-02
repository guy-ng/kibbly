import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../widgets/tip_dialog.dart';

/// Hall of Fame — game-style leaderboard with podium and rankings.
class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  TaskCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(familyMembersProvider);
    final currentMemberAsync = ref.watch(currentMemberProvider);
    final tasksAsync = ref.watch(familyTasksProvider);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Header ──────────────────────────────────────
          _buildHeader(),

          // ─── Tab Bar ─────────────────────────────────────
          SliverToBoxAdapter(child: _buildTabBar()),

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
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Center(child: Text('Error: $e')),
              ),
            ),
            data: (members) {
              final currentMember = currentMemberAsync.valueOrNull;
              final tasks = tasksAsync.valueOrNull ?? [];

              if (members.length <= 1) {
                return SliverToBoxAdapter(child: _buildSmallFamilyState());
              }

              return _buildLeaderboardContent(
                members,
                currentMember,
                tasks,
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Row(
              children: [
                Text(
                  AppStrings.of(context).hallOfFame,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: KibblyTheme.accent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('👑', style: TextStyle(fontSize: 16)),
                      SizedBox(width: 4),
                      Text(
                        'Family',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: KibblyTheme.accent,
                        ),
                      ),
                    ],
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
  // TAB BAR
  // ═══════════════════════════════════════════════════════════

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: KibblyTheme.primary,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: KibblyTheme.textSecondary,
        labelStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        dividerHeight: 0,
        tabs: const [
          Tab(text: '📅 Weekly'),
          Tab(text: '⭐ All-Time'),
          Tab(text: '🏷️ Category'),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // CONTENT
  // ═══════════════════════════════════════════════════════════

  Widget _buildLeaderboardContent(
    List<Member> members,
    Member? currentMember,
    List<Task> tasks,
  ) {
    List<_RankedMember> ranked;

    switch (_tabController.index) {
      case 0: // Weekly
        ranked = _rankByWeekly(members);
        break;
      case 1: // All-Time
        ranked = _rankByAllTime(members);
        break;
      case 2: // By Category
        return SliverToBoxAdapter(
          child: _buildCategoryTab(members, currentMember, tasks),
        );
      default:
        ranked = _rankByWeekly(members);
    }

    return SliverToBoxAdapter(
      child: Column(
        children: [
          // Podium for top 3
          if (ranked.length >= 2) _buildPodium(ranked, currentMember),
          const SizedBox(height: 8),
          // Remaining rankings
          if (ranked.length > 3)
            _buildRankingList(ranked.sublist(3), currentMember, startRank: 4),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PODIUM
  // ═══════════════════════════════════════════════════════════

  Widget _buildPodium(List<_RankedMember> ranked, Member? currentMember) {
    final top3 = ranked.take(3).toList();
    // Re-order for visual: 2nd, 1st, 3rd
    final podiumOrder = <_RankedMember?>[
      top3.length > 1 ? top3[1] : null, // 2nd (left)
      top3[0], // 1st (center, elevated)
      top3.length > 2 ? top3[2] : null, // 3rd (right)
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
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
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: podiumOrder.asMap().entries.map((entry) {
          final idx = entry.key;
          final rm = entry.value;
          if (rm == null) return const SizedBox(width: 80);

          final rank = idx == 0 ? 2 : idx == 1 ? 1 : 3;
          final isMe = rm.member.userId == currentMember?.userId;
          final medal = ['', '🥇', '🥈', '🥉'][rank];
          final podiumHeight = rank == 1 ? 80.0 : rank == 2 ? 56.0 : 40.0;
          final avatarSize = rank == 1 ? 28.0 : 22.0;

          return _buildPodiumSlot(
            rm,
            rank,
            medal,
            podiumHeight,
            avatarSize,
            isMe,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPodiumSlot(
    _RankedMember rm,
    int rank,
    String medal,
    double podiumHeight,
    double avatarSize,
    bool isMe,
  ) {
    final m = rm.member;
    final podiumColors = {
      1: [const Color(0xFFFFD700), const Color(0xFFFFA500)],
      2: [const Color(0xFFC0C0C0), const Color(0xFF909090)],
      3: [const Color(0xFFCD7F32), const Color(0xFF8B5E3C)],
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Medal
        Text(medal, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 6),

        // Avatar
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: isMe
                    ? Border.all(color: KibblyTheme.accent, width: 3)
                    : null,
                boxShadow: isMe
                    ? [
                        BoxShadow(
                          color: KibblyTheme.accent.withOpacity(0.4),
                          blurRadius: 10,
                        ),
                      ]
                    : [],
              ),
              child: CircleAvatar(
                radius: avatarSize,
                backgroundColor: KibblyTheme.primaryLight.withOpacity(0.2),
                backgroundImage: m.avatarUrl != null
                    ? NetworkImage(m.avatarUrl!)
                    : null,
                child: m.avatarUrl == null
                    ? Text(
                        m.displayName.isNotEmpty
                            ? m.displayName[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: avatarSize * 0.7,
                          fontWeight: FontWeight.w800,
                          color: KibblyTheme.primary,
                        ),
                      )
                    : null,
              ),
            ),
            if (isMe)
              Positioned(
                top: -8,
                right: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: KibblyTheme.accent,
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                  ),
                  child: const Text(
                    'YOU',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2D1B69),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),

        // Name
        SizedBox(
          width: 80,
          child: Text(
            m.displayName.length > 10
                ? '${m.displayName.substring(0, 10)}…'
                : m.displayName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: isMe ? FontWeight.w800 : FontWeight.w700,
              color: isMe ? KibblyTheme.primary : KibblyTheme.textPrimary,
            ),
          ),
        ),

        // Points
        Text(
          '${rm.points} pts',
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: KibblyTheme.textSecondary,
          ),
        ),
        if (!isMe)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: GestureDetector(
              onTap: () {
                final currentMember = ref.read(currentMemberProvider).valueOrNull;
                if (currentMember != null) {
                  _openTipDialog(m, currentMember);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: KibblyTheme.accent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                ),
                child: const Text(
                  '🎁 Tip',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF8B6914),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),

        // Podium bar
        Container(
          width: 70,
          height: podiumHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: podiumColors[rank]!,
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // RANKING LIST
  // ═══════════════════════════════════════════════════════════

  void _openTipDialog(Member recipient, Member sender) {
    TipDialog.show(context, recipient: recipient, sender: sender);
  }

  Widget _buildRankingList(
    List<_RankedMember> ranked,
    Member? currentMember, {
    int startRank = 1,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
        children: ranked.asMap().entries.map((entry) {
          final i = entry.key;
          final rm = entry.value;
          final rank = startRank + i;
          final isMe = rm.member.userId == currentMember?.userId;

          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: isMe
                  ? KibblyTheme.primary.withOpacity(0.05)
                  : null,
              border: i < ranked.length - 1
                  ? Border(
                      bottom: BorderSide(
                        color: KibblyTheme.divider.withOpacity(0.5),
                      ),
                    )
                  : null,
            ),
            child: Row(
              children: [
                // Rank number
                SizedBox(
                  width: 32,
                  child: Text(
                    '#$rank',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isMe
                          ? KibblyTheme.primary
                          : KibblyTheme.textSecondary,
                    ),
                  ),
                ),
                // Avatar
                CircleAvatar(
                  radius: 18,
                  backgroundColor:
                      KibblyTheme.primaryLight.withOpacity(0.2),
                  backgroundImage: rm.member.avatarUrl != null
                      ? NetworkImage(rm.member.avatarUrl!)
                      : null,
                  child: rm.member.avatarUrl == null
                      ? Text(
                          rm.member.displayName.isNotEmpty
                              ? rm.member.displayName[0].toUpperCase()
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
                // Name
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          rm.member.displayName,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: isMe
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isMe
                                ? KibblyTheme.primary
                                : KibblyTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: KibblyTheme.accent,
                            borderRadius: BorderRadius.circular(
                              KibblyTheme.radiusFull,
                            ),
                          ),
                          child: const Text(
                            'YOU',
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2D1B69),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Tip button (only for other members)
                if (!isMe && currentMember != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: GestureDetector(
                      onTap: () => _openTipDialog(rm.member, currentMember),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: KibblyTheme.accent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(
                            KibblyTheme.radiusFull,
                          ),
                          border: Border.all(
                            color: KibblyTheme.accent.withOpacity(0.3),
                          ),
                        ),
                        child: const Text(
                          'Tip 🎁',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF8B6914),
                          ),
                        ),
                      ),
                    ),
                  ),
                // Points
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: KibblyTheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🪙', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 3),
                      Text(
                        '${rm.points}',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: KibblyTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // CATEGORY TAB
  // ═══════════════════════════════════════════════════════════

  Widget _buildCategoryTab(
    List<Member> members,
    Member? currentMember,
    List<Task> tasks,
  ) {
    return Column(
      children: [
        // Category dropdown
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
            border: Border.all(color: KibblyTheme.divider),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<TaskCategory>(
              value: _selectedCategory ?? TaskCategory.general,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: KibblyTheme.primary,
              ),
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: KibblyTheme.textPrimary,
              ),
              items: TaskCategory.values.map((cat) {
                final emoji =
                    AppConstants.categoryEmojis[cat.name] ?? '🏠';
                final label =
                    cat.name[0].toUpperCase() + cat.name.substring(1);
                return DropdownMenuItem(
                  value: cat,
                  child: Row(
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Text(label),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (cat) => setState(() => _selectedCategory = cat),
            ),
          ),
        ),

        // Ranked list by category
        _buildCategoryRankings(members, currentMember, tasks),
      ],
    );
  }

  Widget _buildCategoryRankings(
    List<Member> members,
    Member? currentMember,
    List<Task> tasks,
  ) {
    final category = _selectedCategory ?? TaskCategory.general;

    // Count completed tasks in this category per member
    final memberPoints = <String, int>{};
    for (final task in tasks) {
      if (task.isCompleted &&
          task.category == category &&
          task.claimedById != null) {
        memberPoints[task.claimedById!] =
            (memberPoints[task.claimedById!] ?? 0) + task.points;
      }
    }

    final ranked = members.map((m) {
      return _RankedMember(
        member: m,
        points: memberPoints[m.userId] ?? 0,
      );
    }).toList()
      ..sort((a, b) => b.points.compareTo(a.points));

    if (ranked.every((r) => r.points == 0)) {
      return Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        decoration: BoxDecoration(
          color: KibblyTheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(KibblyTheme.radiusXl),
        ),
        child: Column(
          children: [
            Text(
              AppConstants.categoryEmojis[category.name] ?? '🏠',
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 12),
            const Text(
              'No quests completed yet!',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: KibblyTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Be the first to conquer this category!',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                color: KibblyTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return _buildRankingList(ranked, currentMember);
  }

  // ═══════════════════════════════════════════════════════════
  // EMPTY STATE
  // ═══════════════════════════════════════════════════════════

  Widget _buildSmallFamilyState() {
    return Container(
      margin: const EdgeInsets.all(KibblyTheme.spacingLg),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: KibblyTheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusXl),
      ),
      child: const Column(
        children: [
          Text('👑', style: TextStyle(fontSize: 56)),
          SizedBox(height: 16),
          Text(
            'You\'re the Champion!',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Invite more family members to\nmake the leaderboard more exciting!',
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
  // RANKING HELPERS
  // ═══════════════════════════════════════════════════════════

  List<_RankedMember> _rankByWeekly(List<Member> members) {
    return members.map((m) {
      return _RankedMember(member: m, points: m.weeklyPoints);
    }).toList()
      ..sort((a, b) => b.points.compareTo(a.points));
  }

  List<_RankedMember> _rankByAllTime(List<Member> members) {
    return members.map((m) {
      return _RankedMember(member: m, points: m.totalXp);
    }).toList()
      ..sort((a, b) => b.points.compareTo(a.points));
  }
}

/// Helper class for ranked member display
class _RankedMember {
  final Member member;
  final int points;

  _RankedMember({required this.member, required this.points});
}
