import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../widgets/proof_picker.dart';

/// Quest Details — immersive game-style quest scroll view.
class TaskDetailScreen extends ConsumerStatefulWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  bool _isActionLoading = false;

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(familyTasksProvider);
    final memberAsync = ref.watch(effectiveMemberProvider);
    final membersAsync = ref.watch(familyMembersProvider);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: tasksAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: KibblyTheme.primary),
        ),
        error: (e, _) => Center(child: Text('${AppStrings.of(context).error}: $e')),
        data: (tasks) {
          final task = tasks.where((t) => t.id == widget.taskId).firstOrNull;
          if (task == null) {
            return Center(
              child: Text(
                AppStrings.of(context).questNotFound,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }
          return memberAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: KibblyTheme.primary),
            ),
            error: (e, _) => Center(child: Text('${AppStrings.of(context).error}: $e')),
            data: (member) {
              if (member == null) {
                return Center(child: Text(AppStrings.of(context).noMemberProfile));
              }
              final members = membersAsync.valueOrNull ?? [];
              return _buildDetail(context, task, member, members);
            },
          );
        },
      ),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    Task task,
    Member currentMember,
    List<Member> members,
  ) {
    return Stack(
      children: [
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ─── Hero Header ────────────────────────────────
            _buildHeroHeader(task),

            // ─── Quest Info Card ────────────────────────────
            SliverToBoxAdapter(
              child: _buildQuestInfoCard(task, members),
            ),

            // ─── Assignee Section ───────────────────────────
            SliverToBoxAdapter(
              child: _buildAssigneeSection(task, members),
            ),

            // ─── Schedule & Details ─────────────────────────
            SliverToBoxAdapter(
              child: _buildScheduleCard(task),
            ),

            // ─── Photo Proof ────────────────────────────────
            if (task.requiresPhotoProof)
              SliverToBoxAdapter(
                child: _buildPhotoProofSection(task, currentMember),
              ),

            // ─── Task History ───────────────────────────────
            SliverToBoxAdapter(
              child: _buildHistorySection(task, members),
            ),

            // ─── Admin Actions ──────────────────────────────
            if (currentMember.role == MemberRole.admin ||
                task.createdById == currentMember.userId)
              SliverToBoxAdapter(
                child: _buildAdminActions(task),
              ),

            // Bottom padding for action button
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),

        // ─── Fixed Bottom Action Button ─────────────────────
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _buildActionButton(task, currentMember),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HERO HEADER
  // ═══════════════════════════════════════════════════════════

  Widget _buildHeroHeader(Task task) {
    final categoryEmoji =
        AppConstants.categoryEmojis[task.category.name] ?? '🏠';
    final difficultyColor = _getDifficultyColor(task.difficulty);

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
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                Row(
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
                      AppStrings.of(context).questDetails,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Category icon large
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(
                        KibblyTheme.radiusLg,
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        categoryEmoji,
                        style: const TextStyle(fontSize: 36),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                Center(
                  child: Text(
                    task.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Difficulty + Points row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Difficulty stars
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: difficultyColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(
                          KibblyTheme.radiusFull,
                        ),
                        border: Border.all(
                          color: difficultyColor.withOpacity(0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            task.difficultyStars,
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            task.difficulty.name[0].toUpperCase() +
                                task.difficulty.name.substring(1),
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: difficultyColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Points badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: KibblyTheme.accent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(
                          KibblyTheme.radiusFull,
                        ),
                        border: Border.all(
                          color: KibblyTheme.accent.withOpacity(0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🪙', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 4),
                          Text(
                            '${task.points} pts',
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: KibblyTheme.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // QUEST INFO CARD
  // ═══════════════════════════════════════════════════════════

  Widget _buildQuestInfoCard(Task task, List<Member> members) {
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
          Text(
            AppStrings.of(context).questDescription,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            task.description?.isNotEmpty == true
                ? task.description!
                : AppStrings.of(context).noDescription,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              height: 1.5,
              color: KibblyTheme.textSecondary,
            ),
          ),
          if (task.requiresPhotoProof) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: KibblyTheme.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('📸', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.of(context).photoProofRequired,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: KibblyTheme.info,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ASSIGNEE SECTION
  // ═══════════════════════════════════════════════════════════

  Widget _buildAssigneeSection(Task task, List<Member> members) {
    final claimedMember = task.claimedById != null
        ? members.where((m) => m.userId == task.claimedById).firstOrNull
        : null;
    final assignedMember = task.assigneeId != null
        ? members.where((m) => m.id == task.assigneeId).firstOrNull
        : null;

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
            AppStrings.of(context).questChampion,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (claimedMember != null)
            _buildMemberRow(
              claimedMember,
              task.isCompleted ? AppStrings.of(context).questCompleted : AppStrings.of(context).inProgress,
              task.isCompleted ? KibblyTheme.accentGreen : KibblyTheme.primary,
            )
          else if (assignedMember != null)
            _buildMemberRow(
              assignedMember,
              AppStrings.of(context).assigned,
              KibblyTheme.info,
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: KibblyTheme.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                border: Border.all(
                  color: KibblyTheme.accent.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Text('⚔️', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.of(context).openQuest,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: KibblyTheme.textPrimary,
                          ),
                        ),
                        Text(
                          AppStrings.of(context).anyoneCanClaim,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            color: KibblyTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMemberRow(Member m, String status, Color statusColor) {
    return Row(
      children: [
        CircleAvatar(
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
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.displayName,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: KibblyTheme.textPrimary,
                ),
              ),
              Text(
                'Lv${m.level} ${m.levelTitle}',
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  color: KibblyTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: statusColor,
            ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // SCHEDULE CARD
  // ═══════════════════════════════════════════════════════════

  Widget _buildScheduleCard(Task task) {
    final s = AppStrings.of(context);
    final scheduleLabel = {
      TaskSchedule.oneTime: s.oneTime,
      TaskSchedule.daily: s.daily,
      TaskSchedule.weekly: s.weekly,
      TaskSchedule.custom: s.custom,
    }[task.schedule]!;

    final timeSlotLabel =
        AppConstants.timeSlotLabels[task.timeSlot.name] ?? '🕐 Anytime';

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
            AppStrings.of(context).questSchedule,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoChip(scheduleLabel),
              const SizedBox(width: 8),
              _infoChip(timeSlotLabel),
            ],
          ),
          if (task.customDays != null && task.customDays!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildDayChips(task.customDays!),
          ],
          if (task.deadline != null) ...[
            const SizedBox(height: 10),
            _infoChip(
              '⏰ Due: ${_formatDate(task.deadline!)}',
            ),
          ],
          if (task.minAge != null) ...[
            const SizedBox(height: 10),
            _infoChip('👶 Min age: ${task.minAge}+'),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: KibblyTheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: KibblyTheme.primary,
        ),
      ),
    );
  }

  Widget _buildDayChips(List<int> days) {
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: List.generate(7, (i) {
        final isActive = days.contains(i + 1);
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 6),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isActive
                  ? KibblyTheme.primary
                  : KibblyTheme.divider.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                dayLabels[i],
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isActive ? Colors.white : KibblyTheme.textLight,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PHOTO PROOF
  // ═══════════════════════════════════════════════════════════

  Widget _buildPhotoProofSection(Task task, Member currentMember) {
    final isMyClaim = task.claimedById == currentMember.userId;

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
            AppStrings.of(context).photoProof,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (isMyClaim && !task.isCompleted)
            ProofPicker(
              familyId: task.familyId,
              taskId: task.id,
              existingProofUrl: task.photoProofUrl,
              onProofUploaded: (url) async {
                final firestoreService = ref.read(firestoreServiceProvider);
                await firestoreService.updateTask(task.id, {
                  'photoProofUrl': url,
                  'updatedAt': Timestamp.fromDate(DateTime.now()),
                });
              },
            )
          else if (task.photoProofUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              child: Image.network(
                task.photoProofUrl!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: KibblyTheme.divider,
                  child: Center(
                    child: Text(AppStrings.of(context).photoUnavailable),
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: KibblyTheme.divider.withOpacity(0.3),
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              ),
              child: Center(
                child: Text(
                  AppStrings.of(context).noPhotoUploaded,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    color: KibblyTheme.textLight,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // TASK HISTORY
  // ═══════════════════════════════════════════════════════════

  Widget _buildHistorySection(Task task, List<Member> members) {
    final events = <(String, String, DateTime)>[];

    final s = AppStrings.of(context);
    events.add(('📜', s.questCreated, task.createdAt));

    if (task.claimedById != null) {
      final claimer =
          members.where((m) => m.userId == task.claimedById).firstOrNull;
      events.add((
        '⚔️',
        s.claimedQuest(claimer?.displayName ?? '?'),
        task.updatedAt,
      ));
    }

    if (task.completedAt != null) {
      events.add(('✅', s.questCompletedLog, task.completedAt!));
    }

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
            AppStrings.of(context).questHistory,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...events.map((event) {
            final (emoji, text, date) = event;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: KibblyTheme.textPrimary,
                          ),
                        ),
                        Text(
                          _formatDateTime(date),
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 11,
                            color: KibblyTheme.textLight,
                          ),
                        ),
                      ],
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
  // ADMIN ACTIONS
  // ═══════════════════════════════════════════════════════════

  Widget _buildAdminActions(Task task) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => context.push('/tasks/${task.id}/edit'),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: Text(AppStrings.of(context).editQuest),
              style: OutlinedButton.styleFrom(
                foregroundColor: KibblyTheme.primary,
                side: const BorderSide(color: KibblyTheme.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _confirmDelete(task),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: Text(AppStrings.of(context).deleteQuest),
              style: OutlinedButton.styleFrom(
                foregroundColor: KibblyTheme.error,
                side: const BorderSide(color: KibblyTheme.error, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ACTION BUTTON
  // ═══════════════════════════════════════════════════════════

  Widget _buildActionButton(Task task, Member currentMember) {
    final isMyQuest = task.claimedById == currentMember.userId;
    final isOthersClaim =
        task.isClaimed && task.claimedById != currentMember.userId;

    String label;
    Color bgColor;
    VoidCallback? onPressed;
    String? subtitle;

    final s = AppStrings.of(context);
    if (task.isCompleted) {
      label = s.questCompleteLabel;
      bgColor = KibblyTheme.accentGreen;
      onPressed = null;
      subtitle = s.ptsEarned(task.points);
    } else if (isMyQuest) {
      label = s.completeQuest;
      bgColor = KibblyTheme.accentGreen;
      onPressed = () => _completeTask(task, currentMember);
    } else if (isOthersClaim) {
      label = s.questTaken;
      bgColor = KibblyTheme.textLight;
      onPressed = null;
    } else {
      label = s.acceptQuest;
      bgColor = KibblyTheme.primary;
      onPressed = () => _claimTask(task, currentMember);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isActionLoading ? null : onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: bgColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: bgColor.withOpacity(0.6),
                  disabledForegroundColor: Colors.white70,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                  ),
                  elevation: onPressed != null ? 4 : 0,
                  shadowColor: bgColor.withOpacity(0.4),
                ),
                child: _isActionLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        label,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: bgColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ACTIONS
  // ═══════════════════════════════════════════════════════════

  Future<void> _claimTask(Task task, Member member) async {
    setState(() => _isActionLoading = true);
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
            content: Text(AppStrings.of(context).failedToClaimQuestError('$e')),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _completeTask(Task task, Member member) async {
    setState(() => _isActionLoading = true);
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
            content: Text(AppStrings.of(context).failedToCompleteQuestError('$e')),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _confirmDelete(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        ),
        title: Text(
          AppStrings.of(context).deleteQuestTitle,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          AppStrings.of(context).deleteQuestConfirm(task.title),
          style: const TextStyle(fontFamily: 'Nunito'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: KibblyTheme.error,
            ),
            child: Text(AppStrings.of(context).delete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(firestoreServiceProvider).deleteTask(widget.taskId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.of(context).questDeleted),
          backgroundColor: KibblyTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          ),
        ),
      );
      context.pop();
    }
  }

  // ═══════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════

  Color _getDifficultyColor(TaskDifficulty difficulty) {
    switch (difficulty) {
      case TaskDifficulty.easy:
        return KibblyTheme.difficultyEasy;
      case TaskDifficulty.medium:
        return KibblyTheme.difficultyMedium;
      case TaskDifficulty.hard:
        return KibblyTheme.difficultyHard;
      case TaskDifficulty.epic:
        return KibblyTheme.difficultyEpic;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatDateTime(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${months[date.month - 1]} ${date.day} at $hour:$minute';
  }
}
