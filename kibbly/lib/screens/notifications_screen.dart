import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:go_router/go_router.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';

/// Notification type enum for display purposes
enum NotificationType {
  taskClaimed,
  taskCompleted,
  streakMilestone,
  achievementUnlocked,
  rewardRedeemed,
  memberJoined,
  weeklySummary,
}

/// Local notification model (until Firestore notifications collection exists)
class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final String? targetRoute;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.targetRoute,
  });

  String get emoji {
    switch (type) {
      case NotificationType.taskClaimed:
        return '🎯';
      case NotificationType.taskCompleted:
        return '✅';
      case NotificationType.streakMilestone:
        return '🔥';
      case NotificationType.achievementUnlocked:
        return '🏅';
      case NotificationType.rewardRedeemed:
        return '🎁';
      case NotificationType.memberJoined:
        return '👋';
      case NotificationType.weeklySummary:
        return '📊';
    }
  }

  Color get accentColor {
    switch (type) {
      case NotificationType.taskClaimed:
        return KibblyTheme.primary;
      case NotificationType.taskCompleted:
        return KibblyTheme.accentGreen;
      case NotificationType.streakMilestone:
        return KibblyTheme.difficultyHard;
      case NotificationType.achievementUnlocked:
        return KibblyTheme.accent;
      case NotificationType.rewardRedeemed:
        return KibblyTheme.secondary;
      case NotificationType.memberJoined:
        return KibblyTheme.accentBlue;
      case NotificationType.weeklySummary:
        return KibblyTheme.info;
    }
  }
}

/// Activity Feed 📢 — notifications grouped by date.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late List<AppNotification> _notifications;
  // Tracks if user manually marked all as read (for UI feedback)
  // ignore: unused_field
  bool _allRead = false;

  @override
  void initState() {
    super.initState();
    _notifications = _generateSampleNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByDate(_notifications);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Header ──────────────────────────────────────
          _buildHeader(),

          // ─── Content ─────────────────────────────────────
          if (_notifications.isEmpty)
            SliverToBoxAdapter(child: _buildEmptyState())
          else ...[
            // Mark all as read
            SliverToBoxAdapter(child: _buildMarkAllRead()),

            // Grouped notifications
            ...grouped.entries.expand((entry) {
              return [
                SliverToBoxAdapter(
                  child: _buildDateHeader(entry.key),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _buildNotificationItem(entry.value[index]),
                    childCount: entry.value.length,
                  ),
                ),
              ];
            }),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HEADER
  // ═══════════════════════════════════════════════════════════

  Widget _buildHeader() {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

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
                  AppStrings.of(context).activityFeed,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                if (unreadCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: KibblyTheme.secondary.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(
                        KibblyTheme.radiusFull,
                      ),
                    ),
                    child: Text(
                      '$unreadCount new',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: KibblyTheme.secondaryLight,
                      ),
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
  // MARK ALL READ
  // ═══════════════════════════════════════════════════════════

  Widget _buildMarkAllRead() {
    final hasUnread = _notifications.any((n) => !n.isRead);
    if (!hasUnread) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _notifications = _notifications
                    .map((n) => AppNotification(
                          id: n.id,
                          type: n.type,
                          title: n.title,
                          body: n.body,
                          createdAt: n.createdAt,
                          isRead: true,
                          targetRoute: n.targetRoute,
                        ))
                    .toList();
                _allRead = true;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('✅ All marked as read'),
                  backgroundColor: KibblyTheme.accentGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: KibblyTheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.done_all_rounded,
                    color: KibblyTheme.primary,
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Mark all read',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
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

  // ═══════════════════════════════════════════════════════════
  // DATE HEADER
  // ═══════════════════════════════════════════════════════════

  Widget _buildDateHeader(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: KibblyTheme.textSecondary,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // NOTIFICATION ITEM
  // ═══════════════════════════════════════════════════════════

  Widget _buildNotificationItem(AppNotification notification) {
    return GestureDetector(
      onTap: () {
        // Mark as read
        setState(() {
          final idx = _notifications.indexWhere((n) => n.id == notification.id);
          if (idx >= 0) {
            _notifications[idx] = AppNotification(
              id: notification.id,
              type: notification.type,
              title: notification.title,
              body: notification.body,
              createdAt: notification.createdAt,
              isRead: true,
              targetRoute: notification.targetRoute,
            );
          }
        });

        // Navigate if applicable
        if (notification.targetRoute != null) {
          context.push(notification.targetRoute!);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notification.isRead
              ? Colors.white
              : notification.accentColor.withOpacity(0.04),
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          border: notification.isRead
              ? null
              : Border.all(
                  color: notification.accentColor.withOpacity(0.15),
                ),
          boxShadow: [
            BoxShadow(
              color: KibblyTheme.primary.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji icon
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: notification.accentColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(KibblyTheme.radiusSm),
              ),
              child: Center(
                child: Text(
                  notification.emoji,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      fontWeight: notification.isRead
                          ? FontWeight.w600
                          : FontWeight.w800,
                      color: KibblyTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notification.body,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: KibblyTheme.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(notification.createdAt),
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11,
                      color: KibblyTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),

            // Unread dot
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: notification.accentColor,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // EMPTY STATE
  // ═══════════════════════════════════════════════════════════

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.all(KibblyTheme.spacingLg),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: KibblyTheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusXl),
      ),
      child: const Column(
        children: [
          Text('⚔️', style: TextStyle(fontSize: 56)),
          SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Start completing quests to see\nyour activity feed here! ⚔️',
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
  // HELPERS
  // ═══════════════════════════════════════════════════════════

  Map<String, List<AppNotification>> _groupByDate(
    List<AppNotification> notifications,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final thisWeekStart = today.subtract(Duration(days: today.weekday - 1));

    final groups = <String, List<AppNotification>>{};

    for (final n in notifications) {
      final date = DateTime(n.createdAt.year, n.createdAt.month, n.createdAt.day);
      String label;

      if (date == today) {
        label = 'Today';
      } else if (date == yesterday) {
        label = 'Yesterday';
      } else if (date.isAfter(thisWeekStart) || date == thisWeekStart) {
        label = 'This Week';
      } else {
        label = 'Older';
      }

      groups.putIfAbsent(label, () => []).add(n);
    }

    // Ensure order: Today, Yesterday, This Week, Older
    final ordered = <String, List<AppNotification>>{};
    for (final key in ['Today', 'Yesterday', 'This Week', 'Older']) {
      if (groups.containsKey(key)) {
        ordered[key] = groups[key]!;
      }
    }
    return ordered;
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';

    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  /// Generate sample notifications for demo/preview
  List<AppNotification> _generateSampleNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: '1',
        type: NotificationType.taskCompleted,
        title: 'Quest Complete!',
        body: 'You finished "Take out the trash" and earned +10 pts!',
        createdAt: now.subtract(const Duration(minutes: 15)),
        targetRoute: AppRoutes.home,
      ),
      AppNotification(
        id: '2',
        type: NotificationType.streakMilestone,
        title: '5-Day Streak! 🔥',
        body: 'You\'re on fire! +10 bonus points!',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: '3',
        type: NotificationType.taskClaimed,
        title: 'Quest Claimed',
        body: 'Mom claimed "Clean the kitchen" — it\'s in progress!',
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: true,
      ),
      AppNotification(
        id: '4',
        type: NotificationType.achievementUnlocked,
        title: 'Achievement Unlocked! 🏅',
        body: 'You earned "First Steps" — complete your first task!',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        targetRoute: AppRoutes.profile,
      ),
      AppNotification(
        id: '5',
        type: NotificationType.rewardRedeemed,
        title: 'Reward Purchased!',
        body: 'You bought "30 min extra screen time" for 🪙 50!',
        createdAt: now.subtract(const Duration(days: 1, hours: 8)),
        isRead: true,
        targetRoute: AppRoutes.rewardStore,
      ),
      AppNotification(
        id: '6',
        type: NotificationType.memberJoined,
        title: 'New Family Member!',
        body: 'Dad joined the family! Welcome them! 👋',
        createdAt: now.subtract(const Duration(days: 3)),
        isRead: true,
      ),
      AppNotification(
        id: '7',
        type: NotificationType.weeklySummary,
        title: 'Weekly Battle Report',
        body: 'Your family completed 23 quests this week! Check the full report.',
        createdAt: now.subtract(const Duration(days: 5)),
        isRead: true,
        targetRoute: AppRoutes.weeklyReport,
      ),
    ];
  }
}
