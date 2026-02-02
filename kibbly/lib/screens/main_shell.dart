import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';
import '../widgets/member_switcher.dart';

/// Shell widget with game-styled bottom navigation bar.
class MainShell extends ConsumerWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith(AppRoutes.home)) return 0;
    if (location.startsWith(AppRoutes.taskBoard)) return 1;
    if (location.startsWith('/shopping')) return 2;
    if (location.startsWith(AppRoutes.rewardStore)) return 3;
    if (location.startsWith(AppRoutes.profile)) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0: context.go(AppRoutes.home); break;
      case 1: context.go(AppRoutes.taskBoard); break;
      case 2: context.go('/shopping'); break;
      case 3: context.go(AppRoutes.rewardStore); break;
      case 4: context.go(AppRoutes.profile); break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIdx = _currentIndex(context);
    final s = AppStrings.of(context);
    final actingAs = ref.watch(actingAsMemberProvider);
    final currentMember = ref.watch(currentMemberProvider).valueOrNull;
    final isAdmin = currentMember?.role == MemberRole.admin;

    return Scaffold(
      body: Column(
        children: [
          // Acting-as banner
          if (actingAs != null) const MemberSwitcherBanner(),
          Expanded(child: child),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.small(
              heroTag: 'member_switcher_fab',
              onPressed: () => showMemberSwitcherSheet(context, ref),
              backgroundColor: actingAs != null
                  ? const Color(0xFFFFA726)
                  : KibblyTheme.primary,
              child: const Icon(Icons.swap_horiz_rounded,
                  color: Colors.white, size: 22),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: KibblyTheme.primary.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: s.navHome,
                  emoji: '⚔️',
                  isSelected: currentIdx == 0,
                  onTap: () => _onTap(context, 0),
                ),
                _NavItem(
                  icon: Icons.task_alt_rounded,
                  label: s.navQuests,
                  emoji: '📋',
                  isSelected: currentIdx == 1,
                  onTap: () => _onTap(context, 1),
                ),
                _NavItem(
                  icon: Icons.shopping_cart_rounded,
                  label: s.navQuests,
                  emoji: '🛒',
                  isSelected: currentIdx == 2,
                  onTap: () => _onTap(context, 2),
                ),
                _NavItem(
                  icon: Icons.card_giftcard_rounded,
                  label: s.navShop,
                  emoji: '🎁',
                  isSelected: currentIdx == 3,
                  onTap: () => _onTap(context, 3),
                ),
                _NavItem(
                  icon: Icons.person_rounded,
                  label: s.navProfile,
                  emoji: '👤',
                  isSelected: currentIdx == 4,
                  onTap: () => _onTap(context, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A single bottom nav item with game-styled selection indicator.
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? KibblyTheme.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isSelected
                  ? Icon(
                      icon,
                      key: const ValueKey('selected'),
                      size: 26,
                      color: KibblyTheme.primary,
                    )
                  : Icon(
                      icon,
                      key: const ValueKey('unselected'),
                      size: 24,
                      color: KibblyTheme.textLight,
                    ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? KibblyTheme.primary
                    : KibblyTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
