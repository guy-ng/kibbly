import 'package:cloud_firestore/cloud_firestore.dart';

/// A tip sent from one family member to another.
class Tip {
  final String id;
  final String familyId;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final int amount;
  final DateTime createdAt;

  Tip({
    required this.id,
    required this.familyId,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.amount,
    required this.createdAt,
  });

  factory Tip.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Tip(
      id: doc.id,
      familyId: data['familyId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      receiverId: data['receiverId'] ?? '',
      receiverName: data['receiverName'] ?? '',
      amount: data['amount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'familyId': familyId,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'amount': amount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
