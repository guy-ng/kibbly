import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../l10n/locale_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/cloud_functions_service.dart';
import '../utils/theme.dart';
import '../routes/app_router.dart';

/// Family HQ ⚙️ — family settings, members, invite, danger zone.
class FamilySettingsScreen extends ConsumerStatefulWidget {
  const FamilySettingsScreen({super.key});

  @override
  ConsumerState<FamilySettingsScreen> createState() =>
      _FamilySettingsScreenState();
}

class _FamilySettingsScreenState extends ConsumerState<FamilySettingsScreen> {
  bool _notifyTasks = true;
  bool _notifyStreaks = true;
  bool _notifyAchievements = true;
  bool _notifyWeekly = true;

  @override
  Widget build(BuildContext context) {
    final familyAsync = ref.watch(currentFamilyProvider);
    final membersAsync = ref.watch(familyMembersProvider);
    final memberAsync = ref.watch(currentMemberProvider);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Header ──────────────────────────────────────
          _buildHeader(),

          // ─── Content ─────────────────────────────────────
          familyAsync.when(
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
            data: (family) {
              if (family == null) {
                return SliverToBoxAdapter(
                  child: Center(child: Text(AppStrings.of(context).noFamilyFound)),
                );
              }
              final member = memberAsync.valueOrNull;
              final members = membersAsync.valueOrNull ?? [];
              final isAdmin = member?.role == MemberRole.admin;

              return SliverList(
                delegate: SliverChildListDelegate([
                  // Family info
                  _buildFamilyInfoCard(family, isAdmin),

                  // Invite code
                  _buildInviteCodeCard(family),

                  // Members list
                  _buildMembersSection(members, member, family, isAdmin),

                  // Pending off day requests (admin only)
                  if (isAdmin)
                    _buildPendingOffDayRequests(member!, members),

                  // Language switcher
                  _buildLanguageSwitcher(),

                  // Notification preferences
                  _buildNotificationPrefs(),

                  // Leave family
                  _buildLeaveFamily(member, family),

                  // Admin: Delete Family
                  if (isAdmin) _buildDangerZone(family),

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
                  AppStrings.of(context).familyHQ,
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
  // FAMILY INFO CARD
  // ═══════════════════════════════════════════════════════════

  Widget _buildFamilyInfoCard(Family family, bool isAdmin) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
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
          // Family photo
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: KibblyTheme.primaryLight.withOpacity(0.2),
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              image: family.photoUrl != null
                  ? DecorationImage(
                      image: NetworkImage(family.photoUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: family.photoUrl == null
                ? const Center(
                    child: Text('🏠', style: TextStyle(fontSize: 32)),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  family.name,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: KibblyTheme.textPrimary,
                  ),
                ),
                Text(
                  '${family.memberIds.length} members',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    color: KibblyTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isAdmin)
            GestureDetector(
              onTap: () => _editFamilyName(family),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: KibblyTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusSm),
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  color: KibblyTheme.primary,
                  size: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // INVITE CODE
  // ═══════════════════════════════════════════════════════════

  Widget _buildInviteCodeCard(Family family) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            KibblyTheme.primary.withOpacity(0.08),
            KibblyTheme.accentBlue.withOpacity(0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(
          color: KibblyTheme.primary.withOpacity(0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.of(context).familyInviteCode,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.of(context).shareCodeSubtitle,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              color: KibblyTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Code display
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                    border: Border.all(color: KibblyTheme.divider),
                  ),
                  child: Center(
                    child: Text(
                      family.inviteCode,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4,
                        color: KibblyTheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Copy button
              GestureDetector(
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: family.inviteCode),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.of(context).codeCopied),
                      backgroundColor: KibblyTheme.accentGreen,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          KibblyTheme.radiusMd,
                        ),
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: KibblyTheme.primary,
                    borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                  ),
                  child: const Icon(
                    Icons.copy_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // MEMBERS
  // ═══════════════════════════════════════════════════════════

  Widget _buildMembersSection(
    List<Member> members,
    Member? currentMember,
    Family family,
    bool isAdmin,
  ) {
    final sorted = [...members]
      ..sort((a, b) {
        // Admin first, then by level
        if (a.role == MemberRole.admin && b.role != MemberRole.admin) return -1;
        if (b.role == MemberRole.admin && a.role != MemberRole.admin) return 1;
        return b.level.compareTo(a.level);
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
          Row(
            children: [
              Text(
                AppStrings.of(context).members,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: KibblyTheme.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${members.length}',
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: KibblyTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...sorted.map(
            (m) => _buildMemberItem(m, currentMember, isAdmin, family),
          ),

          // Invite button
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => context.push(AppRoutes.inviteMembers),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: KibblyTheme.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                border: Border.all(
                  color: KibblyTheme.primary.withOpacity(0.15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.person_add_rounded,
                    color: KibblyTheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.of(context).inviteNewMember,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: KibblyTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberItem(
    Member m,
    Member? currentMember,
    bool isAdmin,
    Family family,
  ) {
    final isMe = m.userId == currentMember?.userId;
    final roleEmoji = m.role == MemberRole.admin
        ? '👑'
        : m.role == MemberRole.junior
            ? '🌱'
            : '⚔️';

    final weeklyTarget = family.weeklyTargets[m.id] ?? 100;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          // Avatar
          Stack(
            clipBehavior: Clip.none,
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
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Text(roleEmoji, style: const TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Info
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
                          fontWeight:
                              isMe ? FontWeight.w800 : FontWeight.w700,
                          color: isMe
                              ? KibblyTheme.primary
                              : KibblyTheme.textPrimary,
                        ),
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
                Text(
                  'Lv${m.level} ${m.levelTitle} · Target: $weeklyTarget pts/week',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    color: KibblyTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Admin: change role
          if (isAdmin && !isMe)
            PopupMenuButton<MemberRole>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: KibblyTheme.textLight,
                size: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              ),
              onSelected: (role) => _changeRole(m, role),
              itemBuilder: (_) {
                final s = AppStrings.of(context);
                return [
                  PopupMenuItem(
                    value: MemberRole.admin,
                    child: Row(
                      children: [
                        const Text('👑', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(s.admin),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: MemberRole.member,
                    child: Row(
                      children: [
                        const Text('⚔️', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(s.member),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: MemberRole.junior,
                    child: Row(
                      children: [
                        const Text('🌱', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(s.junior),
                      ],
                    ),
                  ),
                ];
              },
            ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PENDING OFF DAY REQUESTS
  // ═══════════════════════════════════════════════════════════

  Widget _buildPendingOffDayRequests(Member currentMember, List<Member> members) {
    final pendingAsync = ref.watch(pendingOffDayEntriesProvider);
    final s = AppStrings.of(context);

    return pendingAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (pending) {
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
              Row(
                children: [
                  Text(
                    s.pendingRequests,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: KibblyTheme.textPrimary,
                    ),
                  ),
                  if (pending.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: KibblyTheme.warning,
                        borderRadius:
                            BorderRadius.circular(KibblyTheme.radiusFull),
                      ),
                      child: Text(
                        '${pending.length}',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2D1B69),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              if (pending.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    s.noPendingRequests,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      color: KibblyTheme.textSecondary,
                    ),
                  ),
                )
              else
                ...pending.map((entry) => _buildPendingOffDayItem(
                    entry, currentMember, members)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPendingOffDayItem(
    OffDayEntry entry,
    Member currentMember,
    List<Member> members,
  ) {
    final s = AppStrings.of(context);
    final memberName = members
        .where((m) => m.id == entry.memberId)
        .map((m) => m.displayName)
        .firstOrNull ?? '?';
    final isSingleDay = entry.startDate == entry.endDate;
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    String fmtDate(DateTime d) => '${d.day} ${months[d.month - 1]}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: KibblyTheme.warning.withOpacity(0.08),
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          border: Border.all(color: KibblyTheme.warning.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🏖️', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        memberName,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: KibblyTheme.textPrimary,
                        ),
                      ),
                      Text(
                        isSingleDay
                            ? fmtDate(entry.startDate)
                            : '${fmtDate(entry.startDate)} - ${fmtDate(entry.endDate)} (${entry.dayCount} days)',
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
            if (entry.reason.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                entry.reason,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  color: KibblyTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () =>
                      _resolveOffDay(entry, OffDayStatus.rejected, currentMember),
                  style: TextButton.styleFrom(
                    foregroundColor: KibblyTheme.error,
                    textStyle: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  child: Text(s.rejectOffDays),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () =>
                      _resolveOffDay(entry, OffDayStatus.approved, currentMember),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KibblyTheme.accentGreen,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(KibblyTheme.radiusFull),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Text(s.approveOffDays),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _resolveOffDay(
    OffDayEntry entry,
    OffDayStatus newStatus,
    Member currentMember,
  ) async {
    try {
      final firestore = ref.read(firestoreServiceProvider);
      await firestore.resolveOffDayEntry(
        entryId: entry.id,
        newStatus: newStatus,
        resolvedByUserId: currentMember.userId,
        memberId: entry.memberId,
        familyId: entry.familyId,
      );
      if (mounted) {
        final s = AppStrings.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newStatus == OffDayStatus.approved
                ? s.offDaysApproved
                : s.offDaysRejected),
            backgroundColor: newStatus == OffDayStatus.approved
                ? KibblyTheme.accentGreen
                : KibblyTheme.error,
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
            content: Text('Error: $e'),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // LANGUAGE SWITCHER
  // ═══════════════════════════════════════════════════════════

  Widget _buildLanguageSwitcher() {
    final s = AppStrings.of(context);
    final localeNotifier = ref.watch(localeProvider.notifier);
    final currentLocale = ref.watch(localeProvider);
    final isHebrew = currentLocale.languageCode == 'he';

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
            s.language,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => localeNotifier.setLocale(const Locale('en')),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: !isHebrew
                          ? KibblyTheme.primary.withOpacity(0.1)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                      border: Border.all(
                        color: !isHebrew
                            ? KibblyTheme.primary
                            : KibblyTheme.divider,
                        width: !isHebrew ? 2 : 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text('🇬🇧', style: TextStyle(fontSize: 28)),
                        const SizedBox(height: 6),
                        Text(
                          'English',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: !isHebrew
                                ? KibblyTheme.primary
                                : KibblyTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => localeNotifier.setLocale(const Locale('he')),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: isHebrew
                          ? KibblyTheme.primary.withOpacity(0.1)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                      border: Border.all(
                        color: isHebrew
                            ? KibblyTheme.primary
                            : KibblyTheme.divider,
                        width: isHebrew ? 2 : 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text('🇮🇱', style: TextStyle(fontSize: 28)),
                        const SizedBox(height: 6),
                        Text(
                          'עברית',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isHebrew
                                ? KibblyTheme.primary
                                : KibblyTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // NOTIFICATION PREFS
  // ═══════════════════════════════════════════════════════════

  Widget _buildNotificationPrefs() {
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
            AppStrings.of(context).notifications,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          _buildToggle(
            AppStrings.of(context).taskUpdates,
            AppStrings.of(context).taskUpdatesDesc,
            _notifyTasks,
            (v) => setState(() => _notifyTasks = v),
          ),
          _buildToggle(
            AppStrings.of(context).streakReminders,
            AppStrings.of(context).streakRemindersDesc,
            _notifyStreaks,
            (v) => setState(() => _notifyStreaks = v),
          ),
          _buildToggle(
            AppStrings.of(context).achievements,
            AppStrings.of(context).achievementsDesc,
            _notifyAchievements,
            (v) => setState(() => _notifyAchievements = v),
          ),
          _buildToggle(
            AppStrings.of(context).weeklySummary,
            AppStrings.of(context).weeklySummaryDesc,
            _notifyWeekly,
            (v) => setState(() => _notifyWeekly = v),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: KibblyTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    color: KibblyTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: KibblyTheme.primary,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // LEAVE FAMILY
  // ═══════════════════════════════════════════════════════════

  Widget _buildLeaveFamily(Member? member, Family family) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: OutlinedButton.icon(
        onPressed: () => _confirmLeaveFamily(),
        icon: const Icon(Icons.exit_to_app_rounded, size: 18),
        label: Text(AppStrings.of(context).leaveFamily),
        style: OutlinedButton.styleFrom(
          foregroundColor: KibblyTheme.error,
          side: const BorderSide(color: KibblyTheme.error, width: 1.5),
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
  // DANGER ZONE
  // ═══════════════════════════════════════════════════════════

  Widget _buildDangerZone(Family family) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: KibblyTheme.error.withOpacity(0.05),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(
          color: KibblyTheme.error.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.of(context).dangerZone,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.error,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.of(context).dangerZoneDesc,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              color: KibblyTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _confirmDeleteFamily(family),
              icon: const Icon(Icons.delete_forever_rounded, size: 18),
              label: Text(AppStrings.of(context).deleteFamilyButton),
              style: ElevatedButton.styleFrom(
                backgroundColor: KibblyTheme.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ACTIONS
  // ═══════════════════════════════════════════════════════════

  Future<void> _editFamilyName(Family family) async {
    final controller = TextEditingController(text: family.name);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        ),
        title: Text(
          AppStrings.of(context).editFamilyName,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: AppStrings.of(context).familyNameLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(AppStrings.of(context).save),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && mounted) {
      final family = ref.read(currentFamilyProvider).valueOrNull;
      if (family != null) {
        await ref.read(firestoreServiceProvider).updateFamily(
          family.copyWith(name: result),
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.of(context).familyNameUpdated(result)),
          backgroundColor: KibblyTheme.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          ),
        ),
      );
    }
  }

  Future<void> _changeRole(Member member, MemberRole newRole) async {
    await ref.read(firestoreServiceProvider).updateMember(
      member.id,
      {'role': newRole.name},
    );
    if (mounted) {
      final s = AppStrings.of(context);
      final roleLabel = newRole == MemberRole.admin ? s.admin : newRole == MemberRole.junior ? s.junior : s.member;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.memberRoleChanged(member.displayName, roleLabel)),
          backgroundColor: KibblyTheme.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          ),
        ),
      );
    }
  }

  Future<void> _confirmLeaveFamily() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        ),
        title: Text(
          AppStrings.of(context).leaveFamilyTitle,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          AppStrings.of(context).leaveFamilyBody,
          style: const TextStyle(fontFamily: 'Nunito'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.of(context).stay),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: KibblyTheme.error,
            ),
            child: Text(AppStrings.of(context).leave),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final cloudFunctions = ref.read(cloudFunctionsServiceProvider);
        await cloudFunctions.leaveFamily();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.of(context).youHaveLeftFamily),
              backgroundColor: KibblyTheme.accentGreen,
            ),
          );
          context.go(AppRoutes.createFamily);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.of(context).failedToLeaveFamily('$e')),
              backgroundColor: KibblyTheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _confirmDeleteFamily(Family family) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        ),
        title: Text(
          AppStrings.of(context).deleteFamilyTitle,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            color: KibblyTheme.error,
          ),
        ),
        content: Text(
          AppStrings.of(context).deleteFamilyBody(family.name),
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
            child: Text(AppStrings.of(context).deleteForever),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final cloudFunctions = ref.read(cloudFunctionsServiceProvider);
        await cloudFunctions.deleteFamily(family.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.of(context).familyDeleted),
              backgroundColor: KibblyTheme.error,
            ),
          );
          context.go(AppRoutes.createFamily);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppStrings.of(context).error}: $e'),
              backgroundColor: KibblyTheme.error,
            ),
          );
        }
      }
    }
  }
}
