/// App-wide constants for Kibbly
class AppConstants {
  AppConstants._();

  // ─── App Info ──────────────────────────────────────────────
  static const String appName = 'Kibbly';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Chores made fun!';

  // ─── Firestore Collections ─────────────────────────────────
  static const String usersCollection = 'users';
  static const String familiesCollection = 'families';
  static const String membersCollection = 'members';
  static const String tasksCollection = 'tasks';
  static const String achievementsCollection = 'achievements';
  static const String memberAchievementsCollection = 'memberAchievements';
  static const String rewardsCollection = 'rewards';
  static const String redemptionsCollection = 'redemptions';
  static const String tipsCollection = 'tips';
  static const String offDayEntriesCollection = 'offDayEntries';

  // ─── Points by Difficulty ──────────────────────────────────
  static const int pointsEasy = 10;
  static const int pointsMedium = 25;
  static const int pointsHard = 50;
  static const int pointsEpic = 100;

  // ─── Level XP Thresholds ───────────────────────────────────
  static const List<int> levelThresholds = [
    0,     // Level 1: Rookie Helper
    100,   // Level 2: Task Apprentice
    300,   // Level 3: Chore Champion
    600,   // Level 4: House Hero
    1000,  // Level 5: Domestic Legend
    1500,  // Level 6: Master of the House
    2500,  // Level 7: Supreme Overlord
    4000,  // Level 8: Household Deity
  ];

  static const List<String> levelTitles = [
    'Rookie Helper',
    'Task Apprentice',
    'Chore Champion',
    'House Hero',
    'Domestic Legend',
    'Master of the House',
    'Supreme Overlord',
    'Household Deity',
  ];

  // ─── Task Categories with Emojis ───────────────────────────
  static const Map<String, String> categoryEmojis = {
    'kitchen': '🍳',
    'bathroom': '🚿',
    'yard': '🌿',
    'bedroom': '🛏️',
    'laundry': '👕',
    'pets': '🐾',
    'general': '🏠',
  };

  // ─── Time Slot Labels ─────────────────────────────────────
  static const Map<String, String> timeSlotLabels = {
    'morning': '🌅 Morning',
    'afternoon': '☀️ Afternoon',
    'evening': '🌙 Evening',
    'anytime': '🕐 Anytime',
  };

  // ─── Default Weekly Target ─────────────────────────────────
  static const double defaultWeeklyTargetPercent = 0.6; // 60%

  // ─── Invite Code Length ────────────────────────────────────
  static const int inviteCodeLength = 6;

  // ─── Storage Paths ─────────────────────────────────────────
  static const String avatarStoragePath = 'avatars';
  static const String proofStoragePath = 'proofs';
  static const String familyPhotoStoragePath = 'families';

  // ─── Animation Durations ───────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration animCelebration = Duration(milliseconds: 1500);
}
