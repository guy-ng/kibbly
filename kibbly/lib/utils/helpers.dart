import 'dart:math';
import 'package:intl/intl.dart';

/// Utility helpers for Kibbly

class Helpers {
  Helpers._();

  /// Generate a random invite code (uppercase alphanumeric)
  static String generateInviteCode({int length = 6}) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // No 0/O/1/I confusion
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Format points with comma separators
  static String formatPoints(int points) {
    return NumberFormat('#,###').format(points);
  }

  /// Format relative time (e.g., "2 hours ago")
  static String timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return DateFormat('MMM d').format(dateTime);
  }

  /// Get greeting based on time of day
  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Calculate XP progress percentage to next level
  static double xpProgress(int currentXp, int currentLevel) {
    const thresholds = [0, 0, 100, 300, 600, 1000, 1500, 2500, 4000];
    final currentThreshold = currentLevel < thresholds.length
        ? thresholds[currentLevel]
        : 4000 + (currentLevel - 8) * 2000;
    final nextThreshold = (currentLevel + 1) < thresholds.length
        ? thresholds[currentLevel + 1]
        : 4000 + (currentLevel - 7) * 2000;
    final range = nextThreshold - currentThreshold;
    if (range <= 0) return 1.0;
    return ((currentXp - currentThreshold) / range).clamp(0.0, 1.0);
  }

  /// Get the start of the current week (Monday)
  static DateTime weekStart() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return DateTime(monday.year, monday.month, monday.day);
  }

  /// Check if a date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Format a date nicely
  static String formatDate(DateTime date) {
    if (isToday(date)) return 'Today';
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    }
    return DateFormat('EEE, MMM d').format(date);
  }
}
