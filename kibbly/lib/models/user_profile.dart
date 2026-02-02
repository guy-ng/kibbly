import 'package:cloud_firestore/cloud_firestore.dart';

/// Top-level user profile (linked to Firebase Auth)
/// A user can belong to one family (v1)
class UserProfile {
  final String id; // Same as Firebase Auth UID
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? familyId; // null if not yet in a family
  final String? memberId; // Their member record ID in the family
  final DateTime? birthDate;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.familyId,
    this.memberId,
    this.birthDate,
    required this.createdAt,
    required this.lastLoginAt,
  });

  bool get hasFamily => familyId != null;

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoUrl: data['photoUrl'],
      familyId: data['familyId'],
      memberId: data['memberId'],
      birthDate: (data['birthDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'familyId': familyId,
      'memberId': memberId,
      'birthDate': birthDate != null ? Timestamp.fromDate(birthDate!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
    };
  }

  UserProfile copyWith({
    String? displayName,
    String? photoUrl,
    String? familyId,
    String? memberId,
    DateTime? birthDate,
    DateTime? lastLoginAt,
  }) {
    return UserProfile(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      familyId: familyId ?? this.familyId,
      memberId: memberId ?? this.memberId,
      birthDate: birthDate ?? this.birthDate,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? DateTime.now(),
    );
  }
}
