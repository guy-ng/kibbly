import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskCategory {
  kitchen,
  bathroom,
  yard,
  bedroom,
  laundry,
  pets,
  general,
}

enum TaskDifficulty {
  easy,    // ⭐     10 pts
  medium,  // ⭐⭐   25 pts
  hard,    // ⭐⭐⭐  50 pts
  epic,    // ⭐⭐⭐⭐ 100 pts
}

enum TaskSchedule {
  oneTime,
  daily,
  weekly,
  custom,
}

enum TaskTimeSlot {
  morning,   // 🌅
  afternoon, // ☀️
  evening,   // 🌙
  anytime,
}

enum TaskStatus {
  available,       // Open for claiming
  claimed,         // Someone took it
  pendingApproval, // Completed, waiting for admin
  approved,        // Admin approved completion
  rejected,        // Admin rejected, needs redo
}

class Task {
  final String id;
  final String familyId;
  final String title;
  final String? description;
  final TaskCategory category;
  final TaskDifficulty difficulty;
  final int points;
  final TaskSchedule schedule;
  final List<int>? customDays; // 1=Mon..7=Sun for custom schedule
  final TaskTimeSlot timeSlot;
  final String? assigneeId;
  final String? claimedById;
  final bool requiresPhotoProof;
  final String? photoProofUrl;
  final int? minAge;
  final DateTime? deadline;
  final TaskStatus status;
  final String createdById;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  Task({
    required this.id,
    required this.familyId,
    required this.title,
    this.description,
    this.category = TaskCategory.general,
    this.difficulty = TaskDifficulty.easy,
    required this.points,
    this.schedule = TaskSchedule.oneTime,
    this.customDays,
    this.timeSlot = TaskTimeSlot.anytime,
    this.assigneeId,
    this.claimedById,
    this.requiresPhotoProof = false,
    this.photoProofUrl,
    this.minAge,
    this.deadline,
    this.status = TaskStatus.available,
    required this.createdById,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  /// Base points by difficulty
  static int pointsForDifficulty(TaskDifficulty difficulty) {
    switch (difficulty) {
      case TaskDifficulty.easy: return 10;
      case TaskDifficulty.medium: return 25;
      case TaskDifficulty.hard: return 50;
      case TaskDifficulty.epic: return 100;
    }
  }

  /// Emoji for difficulty
  String get difficultyStars {
    switch (difficulty) {
      case TaskDifficulty.easy: return '⭐';
      case TaskDifficulty.medium: return '⭐⭐';
      case TaskDifficulty.hard: return '⭐⭐⭐';
      case TaskDifficulty.epic: return '⭐⭐⭐⭐';
    }
  }

  /// Emoji for time slot
  String get timeSlotEmoji {
    switch (timeSlot) {
      case TaskTimeSlot.morning: return '🌅';
      case TaskTimeSlot.afternoon: return '☀️';
      case TaskTimeSlot.evening: return '🌙';
      case TaskTimeSlot.anytime: return '🕐';
    }
  }

  bool get isCompleted =>
      status == TaskStatus.pendingApproval ||
      status == TaskStatus.approved;

  bool get isClaimed => claimedById != null;

  factory Task.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Task(
      id: doc.id,
      familyId: data['familyId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'],
      category: TaskCategory.values.firstWhere(
        (c) => c.name == data['category'],
        orElse: () => TaskCategory.general,
      ),
      difficulty: TaskDifficulty.values.firstWhere(
        (d) => d.name == data['difficulty'],
        orElse: () => TaskDifficulty.easy,
      ),
      points: data['points'] ?? 10,
      schedule: TaskSchedule.values.firstWhere(
        (s) => s.name == data['schedule'],
        orElse: () => TaskSchedule.oneTime,
      ),
      customDays: data['customDays'] != null
          ? List<int>.from(data['customDays'])
          : null,
      timeSlot: TaskTimeSlot.values.firstWhere(
        (t) => t.name == data['timeSlot'],
        orElse: () => TaskTimeSlot.anytime,
      ),
      assigneeId: data['assigneeId'],
      claimedById: data['claimedById'],
      requiresPhotoProof: data['requiresPhotoProof'] ?? false,
      photoProofUrl: data['photoProofUrl'],
      minAge: data['minAge'],
      deadline: (data['deadline'] as Timestamp?)?.toDate(),
      status: TaskStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => TaskStatus.available,
      ),
      createdById: data['createdById'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'familyId': familyId,
      'title': title,
      'description': description,
      'category': category.name,
      'difficulty': difficulty.name,
      'points': points,
      'schedule': schedule.name,
      'customDays': customDays,
      'timeSlot': timeSlot.name,
      'assigneeId': assigneeId,
      'claimedById': claimedById,
      'requiresPhotoProof': requiresPhotoProof,
      'photoProofUrl': photoProofUrl,
      'minAge': minAge,
      'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
      'status': status.name,
      'createdById': createdById,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  Task copyWith({
    String? title,
    String? description,
    TaskCategory? category,
    TaskDifficulty? difficulty,
    int? points,
    TaskSchedule? schedule,
    List<int>? customDays,
    TaskTimeSlot? timeSlot,
    String? assigneeId,
    String? claimedById,
    bool? requiresPhotoProof,
    String? photoProofUrl,
    int? minAge,
    DateTime? deadline,
    TaskStatus? status,
    DateTime? completedAt,
  }) {
    return Task(
      id: id,
      familyId: familyId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      points: points ?? this.points,
      schedule: schedule ?? this.schedule,
      customDays: customDays ?? this.customDays,
      timeSlot: timeSlot ?? this.timeSlot,
      assigneeId: assigneeId ?? this.assigneeId,
      claimedById: claimedById ?? this.claimedById,
      requiresPhotoProof: requiresPhotoProof ?? this.requiresPhotoProof,
      photoProofUrl: photoProofUrl ?? this.photoProofUrl,
      minAge: minAge ?? this.minAge,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      createdById: createdById,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
