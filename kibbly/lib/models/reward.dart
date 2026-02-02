import 'package:cloud_firestore/cloud_firestore.dart';

enum RedemptionStatus {
  pending,  // Kid requested it
  approved, // Parent approved
  rejected, // Parent rejected
}

class Reward {
  final String id;
  final String familyId;
  final String title;
  final String? description;
  final String? icon; // Emoji
  final int cost; // Points to redeem
  final bool isActive;
  final String createdById;
  final DateTime createdAt;

  Reward({
    required this.id,
    required this.familyId,
    required this.title,
    this.description,
    this.icon,
    required this.cost,
    this.isActive = true,
    required this.createdById,
    required this.createdAt,
  });

  factory Reward.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Reward(
      id: doc.id,
      familyId: data['familyId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'],
      icon: data['icon'],
      cost: data['cost'] ?? 0,
      isActive: data['isActive'] ?? true,
      createdById: data['createdById'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'familyId': familyId,
      'title': title,
      'description': description,
      'icon': icon,
      'cost': cost,
      'isActive': isActive,
      'createdById': createdById,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Example rewards for onboarding
  static List<Map<String, dynamic>> get templateRewards => [
    {'title': '30 min extra screen time', 'icon': '📱', 'cost': 50},
    {'title': 'Choose dinner tonight', 'icon': '🍕', 'cost': 100},
    {'title': 'Skip one task (free pass)', 'icon': '🎫', 'cost': 75},
    {'title': 'Movie night pick', 'icon': '🎬', 'cost': 150},
    {'title': 'Bonus allowance', 'icon': '💰', 'cost': 200},
    {'title': 'Special outing', 'icon': '🎢', 'cost': 500},
  ];
}

/// A record of a reward redemption
class Redemption {
  final String id;
  final String rewardId;
  final String memberId;
  final String familyId;
  final int pointsSpent;
  final RedemptionStatus status;
  final String? adminNote;
  final DateTime requestedAt;
  final DateTime? resolvedAt;

  Redemption({
    required this.id,
    required this.rewardId,
    required this.memberId,
    required this.familyId,
    required this.pointsSpent,
    this.status = RedemptionStatus.pending,
    this.adminNote,
    required this.requestedAt,
    this.resolvedAt,
  });

  factory Redemption.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Redemption(
      id: doc.id,
      rewardId: data['rewardId'] ?? '',
      memberId: data['memberId'] ?? '',
      familyId: data['familyId'] ?? '',
      pointsSpent: data['pointsSpent'] ?? 0,
      status: RedemptionStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => RedemptionStatus.pending,
      ),
      adminNote: data['adminNote'],
      requestedAt: (data['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      resolvedAt: (data['resolvedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'rewardId': rewardId,
      'memberId': memberId,
      'familyId': familyId,
      'pointsSpent': pointsSpent,
      'status': status.name,
      'adminNote': adminNote,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
    };
  }
}
