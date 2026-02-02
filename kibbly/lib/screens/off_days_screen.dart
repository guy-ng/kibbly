import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/theme.dart';

/// Screen for managing off days (away days) for family members.
/// Admins can manage any member's off days (auto-approved).
/// Regular members can request off days (pending approval).
class OffDaysScreen extends ConsumerStatefulWidget {
  final String? memberId;

  const OffDaysScreen({super.key, this.memberId});

  @override
  ConsumerState<OffDaysScreen> createState() => _OffDaysScreenState();
}

class _OffDaysScreenState extends ConsumerState<OffDaysScreen> {
  String? _selectedMemberId;

  @override
  void initState() {
    super.initState();
    _selectedMemberId = widget.memberId;
  }

  @override
  Widget build(BuildContext context) {
    final currentMemberAsync = ref.watch(currentMemberProvider);
    final membersAsync = ref.watch(familyMembersProvider);
    final entriesAsync = ref.watch(familyOffDayEntriesProvider);
    final s = AppStrings.of(context);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      appBar: AppBar(
        title: Text(
          s.offDays,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: KibblyTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOffDayRequest(context),
        backgroundColor: KibblyTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: currentMemberAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: KibblyTheme.primary),
        ),
        error: (e, _) => Center(child: Text('${s.error}: $e')),
        data: (currentMember) {
          if (currentMember == null) {
            return Center(child: Text(s.noMemberProfileFound));
          }
          final isAdmin = currentMember.role == MemberRole.admin;
          final members = membersAsync.valueOrNull ?? [];
          final allEntries = entriesAsync.valueOrNull ?? [];

          // If no member selected, default to self
          final targetMemberId = _selectedMemberId ?? currentMember.id;

          // Filter entries for selected member
          final entries = allEntries
              .where((e) => e.memberId == targetMemberId)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return Column(
            children: [
              // Admin: member picker
              if (isAdmin && members.length > 1)
                _buildMemberPicker(members, targetMemberId, s),

              // Entries list
              Expanded(
                child: entries.isEmpty
                    ? _buildEmptyState(s)
                    : _buildEntriesList(
                        entries, currentMember, isAdmin, members, s),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMemberPicker(
      List<Member> members, String selectedId, AppStrings s) {
    final sorted = [...members]
      ..sort((a, b) => a.displayName.compareTo(b.displayName));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: KibblyTheme.primary.withOpacity(0.06),
      child: Row(
        children: [
          const Icon(Icons.person_outline, size: 20, color: KibblyTheme.primary),
          const SizedBox(width: 8),
          Text(
            s.selectMemberForOffDays,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: KibblyTheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                border: Border.all(color: KibblyTheme.divider),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedId,
                  isExpanded: true,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: KibblyTheme.textPrimary,
                  ),
                  items: sorted.map((m) {
                    return DropdownMenuItem(
                      value: m.id,
                      child: Text(m.displayName),
                    );
                  }).toList(),
                  onChanged: (id) {
                    if (id != null) setState(() => _selectedMemberId = id);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppStrings s) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🏖️', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(
              s.offDays,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: KibblyTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              s.noOffDaysSet,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                color: KibblyTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntriesList(
    List<OffDayEntry> entries,
    Member currentMember,
    bool isAdmin,
    List<Member> members,
    AppStrings s,
  ) {
    // Group by status
    final approved =
        entries.where((e) => e.status == OffDayStatus.approved).toList();
    final pending =
        entries.where((e) => e.status == OffDayStatus.pending).toList();
    final rejected =
        entries.where((e) => e.status == OffDayStatus.rejected).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (pending.isNotEmpty) ...[
          _buildSectionHeader(s.pendingApproval, KibblyTheme.warning),
          ...pending.map((e) =>
              _buildEntryCard(e, currentMember, isAdmin, members, s)),
          const SizedBox(height: 16),
        ],
        if (approved.isNotEmpty) ...[
          _buildSectionHeader(s.approved, KibblyTheme.accentGreen),
          ...approved.map((e) =>
              _buildEntryCard(e, currentMember, isAdmin, members, s)),
          const SizedBox(height: 16),
        ],
        if (rejected.isNotEmpty) ...[
          _buildSectionHeader(s.rejected, KibblyTheme.textLight),
          ...rejected.map((e) =>
              _buildEntryCard(e, currentMember, isAdmin, members, s)),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(
    OffDayEntry entry,
    Member currentMember,
    bool isAdmin,
    List<Member> members,
    AppStrings s,
  ) {
    final isSingleDay = entry.startDate == entry.endDate;
    final statusColor = switch (entry.status) {
      OffDayStatus.approved => KibblyTheme.accentGreen,
      OffDayStatus.pending => KibblyTheme.warning,
      OffDayStatus.rejected => KibblyTheme.textLight,
    };
    final statusLabel = switch (entry.status) {
      OffDayStatus.approved => s.approved,
      OffDayStatus.pending => s.pendingApproval,
      OffDayStatus.rejected => s.rejected,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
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
                      isSingleDay
                          ? _formatDate(entry.startDate)
                          : s.offDaysRange(
                              _formatDate(entry.startDate),
                              _formatDate(entry.endDate),
                            ),
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: KibblyTheme.textPrimary,
                      ),
                    ),
                    if (!isSingleDay)
                      Text(
                        '${entry.dayCount} days',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12,
                          color: KibblyTheme.textLight,
                        ),
                      ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: statusColor == KibblyTheme.warning
                        ? const Color(0xFF856404)
                        : statusColor,
                  ),
                ),
              ),
            ],
          ),

          // Reason
          if (entry.reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              entry.reason,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                color: KibblyTheme.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],

          // Admin: approve/reject pending entries
          if (isAdmin && entry.status == OffDayStatus.pending) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _resolveEntry(
                      entry, OffDayStatus.rejected, currentMember),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(s.rejectOffDays),
                  style: TextButton.styleFrom(
                    foregroundColor: KibblyTheme.error,
                    textStyle: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _resolveEntry(
                      entry, OffDayStatus.approved, currentMember),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(s.approveOffDays),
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
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _addOffDayRequest(BuildContext context) async {
    final currentMember = ref.read(currentMemberProvider).valueOrNull;
    if (currentMember == null) return;

    final isAdmin = currentMember.role == MemberRole.admin;
    final targetMemberId = _selectedMemberId ?? currentMember.id;
    final family = ref.read(currentFamilyProvider).valueOrNull;
    if (family == null) return;

    final now = DateTime.now();
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: KibblyTheme.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: KibblyTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (result == null || !mounted) return;

    // Show reason dialog
    final reasonController = TextEditingController();
    final s = AppStrings.of(context);
    final reasonResult = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        ),
        title: Text(
          s.offDays,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
          ),
        ),
        content: TextField(
          controller: reasonController,
          decoration: InputDecoration(
            labelText: s.reason,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
            ),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: Text(s.skip),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, reasonController.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: KibblyTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(s.save),
          ),
        ],
      ),
    );

    if (reasonResult == null || !mounted) return;

    // Admin requests are auto-approved; regular members' are pending
    final status = isAdmin ? OffDayStatus.approved : OffDayStatus.pending;

    final entry = OffDayEntry(
      id: '',
      memberId: targetMemberId,
      familyId: family.id,
      startDate: DateTime(
          result.start.year, result.start.month, result.start.day),
      endDate:
          DateTime(result.end.year, result.end.month, result.end.day),
      reason: reasonResult,
      status: status,
      requestedBy: currentMember.userId,
      approvedBy: isAdmin ? currentMember.userId : null,
      createdAt: DateTime.now(),
    );

    try {
      final firestore = ref.read(firestoreServiceProvider);
      await firestore.createOffDayEntry(entry);

      // If auto-approved (admin), sync the member's denormalized offDays
      if (isAdmin) {
        await firestore.syncMemberOffDays(targetMemberId);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                isAdmin ? s.offDaysApproved : s.offDaysPending),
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
            content: Text('${s.error}: $e'),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _resolveEntry(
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

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}
