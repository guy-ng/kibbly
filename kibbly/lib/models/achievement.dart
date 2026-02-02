import 'package:cloud_firestore/cloud_firestore.dart';

class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon; // Emoji or asset path
  final String? category; // e.g., streaks, speed, teamwork
  final bool isCustom; // Admin-created
  final DateTime? unlockedAt; // null = not yet unlocked (for user context)

  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.category,
    this.isCustom = false,
    this.unlockedAt,
  });

  bool get isUnlocked => unlockedAt != null;

  factory Achievement.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Achievement(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      icon: data['icon'] ?? '🏅',
      category: data['category'],
      isCustom: data['isCustom'] ?? false,
      unlockedAt: (data['unlockedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'icon': icon,
      'category': category,
      'isCustom': isCustom,
      'unlockedAt': unlockedAt != null ? Timestamp.fromDate(unlockedAt!) : null,
    };
  }

  /// Pre-defined starter achievements
  static List<Achievement> get starterAchievements => [
    Achievement(
      id: 'first_steps',
      name: 'First Steps',
      description: 'Complete your first task',
      icon: '👣',
      category: 'milestone',
    ),
    Achievement(
      id: 'early_riser',
      name: 'Early Riser',
      description: 'Complete 5 morning tasks before 7 AM',
      icon: '🌅',
      category: 'time',
    ),
    Achievement(
      id: 'iron_streak',
      name: 'Iron Streak',
      description: '7-day streak on any task',
      icon: '🔥',
      category: 'streak',
    ),
    Achievement(
      id: 'diamond_streak',
      name: 'Diamond Streak',
      description: '30-day streak on any task',
      icon: '💎',
      category: 'streak',
    ),
    Achievement(
      id: 'jack_of_all_trades',
      name: 'Jack of All Trades',
      description: 'Complete tasks in every category',
      icon: '🃏',
      category: 'variety',
    ),
    Achievement(
      id: 'speed_demon',
      name: 'Speed Demon',
      description: 'Earn 10 speed bonuses',
      icon: '⚡',
      category: 'speed',
    ),
    Achievement(
      id: 'team_player',
      name: 'Team Player',
      description: 'Help others 5 times',
      icon: '🤝',
      category: 'teamwork',
    ),
    Achievement(
      id: 'perfectionist',
      name: 'Perfectionist',
      description: 'Hit weekly target 4 weeks in a row',
      icon: '🎯',
      category: 'consistency',
    ),
    Achievement(
      id: 'overachiever',
      name: 'Overachiever',
      description: 'Score 150% of weekly target',
      icon: '🚀',
      category: 'milestone',
    ),
    Achievement(
      id: 'night_owl',
      name: 'Night Owl',
      description: 'Complete all evening tasks for a week',
      icon: '🦉',
      category: 'time',
    ),
  ];
}

/// Tracks which achievements a member has unlocked
class MemberAchievement {
  final String memberId;
  final String achievementId;
  final DateTime unlockedAt;

  MemberAchievement({
    required this.memberId,
    required this.achievementId,
    required this.unlockedAt,
  });

  factory MemberAchievement.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MemberAchievement(
      memberId: data['memberId'] ?? '',
      achievementId: data['achievementId'] ?? '',
      unlockedAt: (data['unlockedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'memberId': memberId,
      'achievementId': achievementId,
      'unlockedAt': Timestamp.fromDate(unlockedAt),
    };
  }
}
