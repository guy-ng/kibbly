import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../widgets/quest_card.dart';

/// Quest Log — full task board with filters, tabs, and category chips.
class TaskBoardScreen extends ConsumerStatefulWidget {
  const TaskBoardScreen({super.key});

  @override
  ConsumerState<TaskBoardScreen> createState() => _TaskBoardScreenState();
}

class _TaskBoardScreenState extends ConsumerState<TaskBoardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Filters
  TaskTimeSlot? _selectedTimeSlot;
  TaskCategory? _selectedCategory;

  static const _statusTabs = ['Available', 'My Quests', 'Completed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memberAsync = ref.watch(effectiveMemberProvider);
    final tasksAsync = ref.watch(familyTasksProvider);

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
            return Center(child: Text(AppStrings.of(context).noMemberProfileFound));
          }
          return _buildBody(context, member, tasksAsync);
        },
      ),
      floatingActionButton: memberAsync.whenOrNull(
        data: (member) {
          if (member == null || member.role != MemberRole.admin) return null;
          return _buildFab(context);
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    Member member,
    AsyncValue<List<Task>> tasksAsync,
  ) {
    return RefreshIndicator(
      color: KibblyTheme.primary,
      onRefresh: () async {
        ref.invalidate(familyTasksProvider);
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // ─── Header ──────────────────────────────────────
          _buildHeader(),

          // ─── Time Slot Filter ────────────────────────────
          SliverToBoxAdapter(child: _buildTimeSlotChips()),

          // ─── Category Filter ─────────────────────────────
          SliverToBoxAdapter(child: _buildCategoryChips()),

          // ─── Status Tabs ─────────────────────────────────
          SliverToBoxAdapter(child: _buildStatusTabs()),

          // ─── Quest List ──────────────────────────────────
          tasksAsync.when(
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
              child: _buildErrorState('$e'),
            ),
            data: (tasks) => _buildQuestList(tasks, member),
          ),

          // Bottom padding for FAB
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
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
                  AppStrings.of(context).questLog,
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
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.filter_list_rounded,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _activeFilterCount > 0
                            ? AppStrings.of(context).activeFilters(_activeFilterCount)
                            : AppStrings.of(context).activeFilter,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withOpacity(0.9),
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

  int get _activeFilterCount {
    int count = 0;
    if (_selectedTimeSlot != null) count++;
    if (_selectedCategory != null) count++;
    return count;
  }

  // ═══════════════════════════════════════════════════════════
  // TIME SLOT CHIPS
  // ═══════════════════════════════════════════════════════════

  Widget _buildTimeSlotChips() {
    final s = AppStrings.of(context);
    final slots = [
      (null, s.all, '🗂️'),
      (TaskTimeSlot.morning, s.morning, '🌅'),
      (TaskTimeSlot.afternoon, s.afternoon, '☀️'),
      (TaskTimeSlot.evening, s.evening, '🌙'),
      (TaskTimeSlot.anytime, s.anytime, '🕐'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: slots.map((s) {
            final (slot, label, emoji) = s;
            final isSelected = _selectedTimeSlot == slot;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: GestureDetector(
                onTap: () => setState(() => _selectedTimeSlot = slot),
                child: AnimatedContainer(
                  duration: AppConstants.animFast,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? KibblyTheme.primary
                        : Colors.white,
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                    border: Border.all(
                      color: isSelected
                          ? KibblyTheme.primary
                          : KibblyTheme.divider,
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: KibblyTheme.primary.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : KibblyTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // CATEGORY CHIPS
  // ═══════════════════════════════════════════════════════════

  Widget _buildCategoryChips() {
    final s = AppStrings.of(context);
    final catNames = s.categoryNames;
    final categories = [
      (null, s.all, '🏠'),
      ...TaskCategory.values.map((c) => (
            c,
            catNames[c.name] ?? (c.name[0].toUpperCase() + c.name.substring(1)),
            AppConstants.categoryEmojis[c.name] ?? '🏠',
          )),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: categories.map((c) {
            final (cat, label, emoji) = c;
            final isSelected = _selectedCategory == cat;
            final color = cat != null
                ? KibblyTheme.categoryColors[cat.name] ??
                    KibblyTheme.textLight
                : KibblyTheme.primary;

            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat),
                child: AnimatedContainer(
                  duration: AppConstants.animFast,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withOpacity(0.15)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                    border: Border.all(
                      color: isSelected ? color : KibblyTheme.divider,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 4),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? color : KibblyTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // STATUS TABS
  // ═══════════════════════════════════════════════════════════

  Widget _buildStatusTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        onTap: (_) => setState(() {}),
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
        tabs: [
          Tab(text: AppStrings.of(context).available),
          Tab(text: AppStrings.of(context).myQuests),
          Tab(text: AppStrings.of(context).completed),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // QUEST LIST
  // ═══════════════════════════════════════════════════════════

  Widget _buildQuestList(List<Task> allTasks, Member member) {
    // Apply filters
    var tasks = allTasks.where((t) {
      if (_selectedTimeSlot != null && t.timeSlot != _selectedTimeSlot) {
        return false;
      }
      if (_selectedCategory != null && t.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    // Apply status tab filter
    final tabIndex = _tabController.index;
    switch (tabIndex) {
      case 0: // Available
        tasks = tasks
            .where((t) => t.status == TaskStatus.available)
            .toList();
        break;
      case 1: // My Quests
        tasks = tasks
            .where((t) =>
                t.claimedById == member.userId &&
                !t.isCompleted)
            .toList();
        break;
      case 2: // Completed
        tasks = tasks.where((t) => t.isCompleted).toList();
        break;
    }

    // Sort
    tasks.sort((a, b) {
      // Epic first, then by points descending
      if (a.difficulty == TaskDifficulty.epic &&
          b.difficulty != TaskDifficulty.epic) return -1;
      if (b.difficulty == TaskDifficulty.epic &&
          a.difficulty != TaskDifficulty.epic) return 1;
      return b.points.compareTo(a.points);
    });

    if (tasks.isEmpty) {
      return SliverToBoxAdapter(
        child: _buildEmptyState(tabIndex),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final task = tasks[index];
          return QuestCard(
            task: task,
            currentUserId: member.userId,
            onTap: () => context.push('/tasks/${task.id}'),
            onClaim: () => _claimTask(task, member),
            onComplete: () => _completeTask(task, member),
          );
        },
        childCount: tasks.length,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // EMPTY / ERROR STATES
  // ═══════════════════════════════════════════════════════════

  Widget _buildEmptyState(int tabIndex) {
    final s = AppStrings.of(context);
    final emptyStates = [
      (
        '🏰',
        s.noQuestsAvailable,
        s.noQuestsAvailableSubtitle,
      ),
      (
        '🗡️',
        s.noActiveQuests,
        s.noActiveQuestsSubtitle,
      ),
      (
        '📜',
        s.noCompletedQuests,
        s.noCompletedQuestsSubtitle,
      ),
    ];

    final (emoji, title, subtitle) = emptyStates[tabIndex];

    return Container(
      margin: const EdgeInsets.all(KibblyTheme.spacingLg),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: KibblyTheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusXl),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: KibblyTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('😵', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            AppStrings.of(context).questLogError,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13,
              color: KibblyTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // FAB
  // ═══════════════════════════════════════════════════════════

  Widget _buildFab(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [KibblyTheme.primary, KibblyTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.createTask),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Text(
          '⚔️',
          style: TextStyle(fontSize: 26),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ACTIONS
  // ═══════════════════════════════════════════════════════════

  Future<void> _claimTask(Task task, Member member) async {
    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.updateTask(task.id, {
        'claimedById': member.userId,
        'status': TaskStatus.claimed.name,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
      if (mounted) {
        final s = AppStrings.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.questAccepted),
            backgroundColor: KibblyTheme.primary,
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
            content: Text(AppStrings.of(context).failedToClaimQuestError('$e')),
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
        final s = AppStrings.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Text(s.questComplete),
                Text(
                  s.questCompletePoints(task.points),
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
            content: Text(AppStrings.of(context).failedToCompleteQuestError('$e')),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    }
  }
}
