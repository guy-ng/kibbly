import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/theme.dart';

/// Banner shown when an admin is acting as another family member.
class MemberSwitcherBanner extends ConsumerWidget {
  const MemberSwitcherBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actingAs = ref.watch(actingAsMemberProvider);
    if (actingAs == null) return const SizedBox.shrink();

    final s = AppStrings.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFA726), Color(0xFFFFB74D)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 14,
              backgroundColor: Colors.white.withOpacity(0.3),
              backgroundImage: actingAs.avatarUrl != null
                  ? NetworkImage(actingAs.avatarUrl!)
                  : null,
              child: actingAs.avatarUrl == null
                  ? Text(
                      actingAs.displayName.isNotEmpty
                          ? actingAs.displayName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            // Label
            Expanded(
              child: Text(
                s.actingAsBanner(actingAs.displayName),
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Close button
            GestureDetector(
              onTap: () {
                ref.read(actingAsMemberProvider.notifier).state = null;
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows a bottom sheet to select which family member to act as.
/// Only callable by admin members.
void showMemberSwitcherSheet(BuildContext context, WidgetRef ref) {
  final currentMember = ref.read(currentMemberProvider).valueOrNull;
  if (currentMember == null) return;

  if (currentMember.role != MemberRole.admin) {
    final s = AppStrings.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.onlyAdminsCanSwitch),
        backgroundColor: KibblyTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        ),
      ),
    );
    return;
  }

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return _MemberSwitcherSheet(currentMember: currentMember);
    },
  );
}

class _MemberSwitcherSheet extends ConsumerWidget {
  final Member currentMember;

  const _MemberSwitcherSheet({required this.currentMember});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(familyMembersProvider);
    final actingAs = ref.watch(actingAsMemberProvider);
    final s = AppStrings.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: KibblyTheme.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.selectMember,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // "Back to Myself" option
          _MemberTile(
            name: s.actAsMyself,
            emoji: '👤',
            isSelected: actingAs == null,
            onTap: () {
              ref.read(actingAsMemberProvider.notifier).state = null;
              Navigator.pop(context);
            },
          ),

          const Divider(height: 1),

          // Family members list
          membersAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: KibblyTheme.primary),
            ),
            error: (_, __) => const SizedBox.shrink(),
            data: (members) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: members.map((m) {
                  final isSelected = actingAs?.id == m.id;
                  final isSelf = m.id == currentMember.id;
                  return _MemberTile(
                    name: isSelf ? '${m.displayName} (${s.you})' : m.displayName,
                    avatarUrl: m.avatarUrl,
                    isSelected: isSelected,
                    onTap: () {
                      if (isSelf) {
                        ref.read(actingAsMemberProvider.notifier).state = null;
                      } else {
                        ref.read(actingAsMemberProvider.notifier).state = m;
                      }
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final String? emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _MemberTile({
    required this.name,
    this.avatarUrl,
    this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: emoji != null
          ? CircleAvatar(
              radius: 18,
              backgroundColor: KibblyTheme.primaryLight.withOpacity(0.2),
              child: Text(emoji!, style: const TextStyle(fontSize: 18)),
            )
          : CircleAvatar(
              radius: 18,
              backgroundColor: KibblyTheme.primaryLight.withOpacity(0.2),
              backgroundImage:
                  avatarUrl != null ? NetworkImage(avatarUrl!) : null,
              child: avatarUrl == null
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: KibblyTheme.primary,
                      ),
                    )
                  : null,
            ),
      title: Text(
        name,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 15,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isSelected ? KibblyTheme.primary : KibblyTheme.textPrimary,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded,
              color: KibblyTheme.primary, size: 22)
          : null,
    );
  }
}
