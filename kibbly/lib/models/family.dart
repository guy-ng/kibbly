import 'package:cloud_firestore/cloud_firestore.dart';

class Family {
  final String id;
  final String name;
  final String? photoUrl;
  final String adminId;
  final String inviteCode;
  final List<String> memberIds;
  final Map<String, int> weeklyTargets; // memberId -> target points
  final DateTime createdAt;
  final DateTime updatedAt;

  Family({
    required this.id,
    required this.name,
    this.photoUrl,
    required this.adminId,
    required this.inviteCode,
    this.memberIds = const [],
    this.weeklyTargets = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory Family.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Family(
      id: doc.id,
      name: data['name'] ?? '',
      photoUrl: data['photoUrl'],
      adminId: data['adminId'] ?? '',
      inviteCode: data['inviteCode'] ?? '',
      memberIds: List<String>.from(data['memberIds'] ?? []),
      weeklyTargets: Map<String, int>.from(data['weeklyTargets'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'photoUrl': photoUrl,
      'adminId': adminId,
      'inviteCode': inviteCode,
      'memberIds': memberIds,
      'weeklyTargets': weeklyTargets,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Family copyWith({
    String? name,
    String? photoUrl,
    String? adminId,
    String? inviteCode,
    List<String>? memberIds,
    Map<String, int>? weeklyTargets,
    DateTime? updatedAt,
  }) {
    return Family(
      id: id,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      adminId: adminId ?? this.adminId,
      inviteCode: inviteCode ?? this.inviteCode,
      memberIds: memberIds ?? this.memberIds,
      weeklyTargets: weeklyTargets ?? this.weeklyTargets,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
