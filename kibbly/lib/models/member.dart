import 'package:cloud_firestore/cloud_firestore.dart';

/// Roles within a family
enum MemberRole {
  admin,  // Can manage tasks, approve completions, set rewards
  member, // Can claim/complete tasks, suggest rewards
  junior, // Limited permissions, parental controls apply
}

class Member {
  final String id;
  final String familyId;
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final MemberRole role;
  final int totalXp;
  final int level;
  final int walletBalance; // Spendable points (separate from XP)
  final int weeklyPoints;
  final int currentStreak;
  final int longestStreak;
  final DateTime? dateOfBirth;
  final DateTime joinedAt;
  final List<DateTime> offDays; // List of dates when member is away

  Member({
    required this.id,
    required this.familyId,
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    this.role = MemberRole.member,
    this.totalXp = 0,
    this.level = 1,
    this.walletBalance = 0,
    this.weeklyPoints = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.dateOfBirth,
    required this.joinedAt,
    this.offDays = const [],
  });

  /// Check if a given date is an off day for this member (date-only comparison)
  bool isOffDay(DateTime date) {
    return offDays.any(
      (d) => d.year == date.year && d.month == date.month && d.day == date.day,
    );
  }

  /// Get the level title based on current level
  String get levelTitle {
    switch (level) {
      case 1: return 'Rookie Helper';
      case 2: return 'Task Apprentice';
      case 3: return 'Chore Champion';
      case 4: return 'House Hero';
      case 5: return 'Domestic Legend';
      case 6: return 'Master of the House';
      case 7: return 'Supreme Overlord';
      case 8: return 'Household Deity';
      default: return 'Legendary (Lvl $level)';
    }
  }

  /// XP required for next level
  static int xpForLevel(int level) {
    const thresholds = [0, 0, 100, 300, 600, 1000, 1500, 2500, 4000];
    if (level < thresholds.length) return thresholds[level];
    return 4000 + (level - 8) * 2000;
  }

  /// Calculate level from total XP
  static int levelFromXp(int xp) {
    int lvl = 1;
    while (xp >= xpForLevel(lvl + 1)) {
      lvl++;
    }
    return lvl;
  }

  factory Member.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Member(
      id: doc.id,
      familyId: data['familyId'] ?? '',
      userId: data['userId'] ?? '',
      displayName: data['displayName'] ?? '',
      avatarUrl: data['avatarUrl'],
      role: MemberRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => MemberRole.member,
      ),
      totalXp: data['totalXp'] ?? 0,
      level: data['level'] ?? 1,
      walletBalance: data['walletBalance'] ?? 0,
      weeklyPoints: data['weeklyPoints'] ?? 0,
      currentStreak: data['currentStreak'] ?? 0,
      longestStreak: data['longestStreak'] ?? 0,
      dateOfBirth: (data['dateOfBirth'] as Timestamp?)?.toDate(),
      joinedAt: (data['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      offDays: (data['offDays'] as List<dynamic>?)
              ?.map((e) {
                final dt = (e as Timestamp).toDate();
                return DateTime(dt.year, dt.month, dt.day);
              })
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'familyId': familyId,
      'userId': userId,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'role': role.name,
      'totalXp': totalXp,
      'level': level,
      'walletBalance': walletBalance,
      'weeklyPoints': weeklyPoints,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'joinedAt': Timestamp.fromDate(joinedAt),
      'offDays': offDays.map((d) => Timestamp.fromDate(d)).toList(),
    };
  }

  Member copyWith({
    String? displayName,
    String? avatarUrl,
    MemberRole? role,
    int? totalXp,
    int? level,
    int? walletBalance,
    int? weeklyPoints,
    int? currentStreak,
    int? longestStreak,
    DateTime? dateOfBirth,
    List<DateTime>? offDays,
  }) {
    return Member(
      id: id,
      familyId: familyId,
      userId: userId,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      totalXp: totalXp ?? this.totalXp,
      level: level ?? this.level,
      walletBalance: walletBalance ?? this.walletBalance,
      weeklyPoints: weeklyPoints ?? this.weeklyPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      joinedAt: joinedAt,
      offDays: offDays ?? this.offDays,
    );
  }
}
