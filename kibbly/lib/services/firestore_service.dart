import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../utils/constants.dart';

/// Handles all Firestore CRUD operations
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Users ───────────────────────────────────────────────────

  Future<void> createUserProfile(UserProfile profile) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(profile.id)
        .set(profile.toFirestore());
  }

  Future<UserProfile?> getUserProfile(String userId) async {
    final doc = await _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .get();
    if (!doc.exists) return null;
    return UserProfile.fromFirestore(doc);
  }

  Stream<UserProfile?> userProfileStream(String userId) {
    return _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserProfile.fromFirestore(doc) : null);
  }

  // ─── Families ────────────────────────────────────────────────

  Future<String> createFamily(Family family) async {
    final docRef = await _db
        .collection(AppConstants.familiesCollection)
        .add(family.toFirestore());
    return docRef.id;
  }

  Future<Family?> getFamily(String familyId) async {
    final doc = await _db
        .collection(AppConstants.familiesCollection)
        .doc(familyId)
        .get();
    if (!doc.exists) return null;
    return Family.fromFirestore(doc);
  }

  Future<void> updateFamily(Family family) async {
    await _db
        .collection(AppConstants.familiesCollection)
        .doc(family.id)
        .update(family.toFirestore());
  }

  /// @deprecated Use CloudFunctionsService.lookupFamilyByInviteCode instead.
  /// Direct Firestore query for invite codes is no longer allowed by security rules.
  /// This method is kept for backward compatibility but will throw if called.
  Future<Family?> getFamilyByInviteCode(String code) async {
    // This query is now handled by the lookupFamilyByInviteCode Cloud Function
    // for security. Direct client queries on inviteCode are blocked.
    throw UnsupportedError(
      'Use CloudFunctionsService.lookupFamilyByInviteCode() instead. '
      'Direct invite code queries are no longer allowed by security rules.',
    );
  }

  Stream<Family?> familyStream(String familyId) {
    return _db
        .collection(AppConstants.familiesCollection)
        .doc(familyId)
        .snapshots()
        .map((doc) => doc.exists ? Family.fromFirestore(doc) : null);
  }

  // ─── Members ─────────────────────────────────────────────────

  Future<String> addMember(Member member) async {
    final docRef = await _db
        .collection(AppConstants.membersCollection)
        .add(member.toFirestore());
    return docRef.id;
  }

  Stream<List<Member>> familyMembersStream(String familyId) {
    return _db
        .collection(AppConstants.membersCollection)
        .where('familyId', isEqualTo: familyId)
        .snapshots()
        .map((snap) => snap.docs.map(Member.fromFirestore).toList());
  }

  Future<void> updateMember(String memberId, Map<String, dynamic> data) async {
    await _db.collection(AppConstants.membersCollection).doc(memberId).update(data);
  }

  /// Update just the offDays field on a member document
  Future<void> setMemberOffDays(String memberId, List<DateTime> offDays) async {
    await _db.collection(AppConstants.membersCollection).doc(memberId).update({
      'offDays': offDays.map((d) => Timestamp.fromDate(d)).toList(),
    });
  }

  // ─── Off Day Entries ─────────────────────────────────────────

  /// Create a new off day entry (request)
  Future<String> createOffDayEntry(OffDayEntry entry) async {
    final docRef = await _db
        .collection(AppConstants.offDayEntriesCollection)
        .add(entry.toFirestore());
    return docRef.id;
  }

  /// Update an off day entry (e.g. approve/reject)
  Future<void> updateOffDayEntry(
      String entryId, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.offDayEntriesCollection)
        .doc(entryId)
        .update(data);
  }

  /// Delete an off day entry
  Future<void> deleteOffDayEntry(String entryId) async {
    await _db
        .collection(AppConstants.offDayEntriesCollection)
        .doc(entryId)
        .delete();
  }

  /// Stream all off day entries for a family (all statuses)
  Stream<List<OffDayEntry>> familyOffDayEntriesStream(String familyId) {
    return _db
        .collection(AppConstants.offDayEntriesCollection)
        .where('familyId', isEqualTo: familyId)
        .orderBy('startDate', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(OffDayEntry.fromFirestore).toList());
  }

  /// Stream pending off day entries for a family (admin view)
  Stream<List<OffDayEntry>> pendingOffDayEntriesStream(String familyId) {
    return _db
        .collection(AppConstants.offDayEntriesCollection)
        .where('familyId', isEqualTo: familyId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(OffDayEntry.fromFirestore).toList());
  }

  /// Stream off day entries for a specific member
  Stream<List<OffDayEntry>> memberOffDayEntriesStream(String memberId) {
    return _db
        .collection(AppConstants.offDayEntriesCollection)
        .where('memberId', isEqualTo: memberId)
        .orderBy('startDate', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(OffDayEntry.fromFirestore).toList());
  }

  /// Approve or reject an off day entry and sync the member's offDays field
  Future<void> resolveOffDayEntry({
    required String entryId,
    required OffDayStatus newStatus,
    required String resolvedByUserId,
    required String memberId,
    required String familyId,
  }) async {
    // 1. Update the entry status
    await updateOffDayEntry(entryId, {
      'status': newStatus.name,
      'approvedBy': resolvedByUserId,
    });

    // 2. Re-sync the member's denormalized offDays field from all approved entries
    await syncMemberOffDays(memberId);
  }

  /// Re-compute and store the member's offDays from all approved entries
  Future<void> syncMemberOffDays(String memberId) async {
    final snap = await _db
        .collection(AppConstants.offDayEntriesCollection)
        .where('memberId', isEqualTo: memberId)
        .where('status', isEqualTo: 'approved')
        .get();

    final allDates = <DateTime>{};
    for (final doc in snap.docs) {
      final entry = OffDayEntry.fromFirestore(doc);
      allDates.addAll(entry.allDates);
    }

    // Only keep today and future dates
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final futureDates = allDates.where((d) => !d.isBefore(today)).toList()
      ..sort();

    await setMemberOffDays(memberId, futureDates);
  }

  // ─── Tasks ───────────────────────────────────────────────────

  Future<String> createTask(Task task) async {
    final docRef = await _db
        .collection(AppConstants.tasksCollection)
        .add(task.toFirestore());
    return docRef.id;
  }

  Future<void> updateTask(String taskId, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.tasksCollection)
        .doc(taskId)
        .update(data);
  }

  Stream<List<Task>> familyTasksStream(String familyId) {
    return _db
        .collection(AppConstants.tasksCollection)
        .where('familyId', isEqualTo: familyId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Task.fromFirestore).toList());
  }

  Future<void> deleteTask(String taskId) async {
    await _db.collection(AppConstants.tasksCollection).doc(taskId).delete();
  }

  Stream<List<Task>> todayTasksStream(String familyId) {
    return _db
        .collection(AppConstants.tasksCollection)
        .where('familyId', isEqualTo: familyId)
        .where('status', whereIn: ['available', 'claimed'])
        .snapshots()
        .map((snap) => snap.docs.map(Task.fromFirestore).toList());
  }

  // ─── Rewards ─────────────────────────────────────────────────

  Future<String> createReward(Reward reward) async {
    final docRef = await _db
        .collection(AppConstants.rewardsCollection)
        .add(reward.toFirestore());
    return docRef.id;
  }

  Stream<List<Reward>> familyRewardsStream(String familyId) {
    return _db
        .collection(AppConstants.rewardsCollection)
        .where('familyId', isEqualTo: familyId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map(Reward.fromFirestore).toList());
  }

  // ─── Achievements ───────────────────────────────────────────

  Stream<List<MemberAchievement>> memberAchievementsStream(String memberId) {
    return _db
        .collection(AppConstants.memberAchievementsCollection)
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snap) => snap.docs.map(MemberAchievement.fromFirestore).toList());
  }

  Future<void> unlockAchievement(MemberAchievement achievement) async {
    await _db
        .collection(AppConstants.memberAchievementsCollection)
        .add(achievement.toFirestore());
  }

  // ─── Redemptions ────────────────────────────────────────────

  Future<String> createRedemption(Redemption redemption) async {
    final docRef = await _db
        .collection(AppConstants.redemptionsCollection)
        .add(redemption.toFirestore());
    return docRef.id;
  }

  Stream<List<Redemption>> pendingRedemptionsStream(String familyId) {
    return _db
        .collection(AppConstants.redemptionsCollection)
        .where('familyId', isEqualTo: familyId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snap) => snap.docs.map(Redemption.fromFirestore).toList());
  }

  // ─── Tips ────────────────────────────────────────────────────

  /// Send a tip by creating a tip document.
  /// The onTipCreate Cloud Function handles wallet balance transfer atomically.
  Future<void> sendTip({
    required String familyId,
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
    required int amount,
  }) async {
    if (amount <= 0) throw Exception('Amount must be positive');
    if (senderId == receiverId) throw Exception('Cannot tip yourself');

    await _db.collection(AppConstants.tipsCollection).add({
      'familyId': familyId,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'amount': amount,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Stream of tips involving a specific member (sent or received).
  Stream<List<Tip>> memberTipsStream(String familyId, String memberId) {
    // Firestore doesn't support OR queries across different fields in a single query,
    // so we merge two streams: tips sent + tips received.
    final sentStream = _db
        .collection(AppConstants.tipsCollection)
        .where('familyId', isEqualTo: familyId)
        .where('senderId', isEqualTo: memberId)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs.map(Tip.fromFirestore).toList());

    final receivedStream = _db
        .collection(AppConstants.tipsCollection)
        .where('familyId', isEqualTo: familyId)
        .where('receiverId', isEqualTo: memberId)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs.map(Tip.fromFirestore).toList());

    // Combine both streams
    return sentStream.asyncExpand((sentTips) {
      return receivedStream.map((receivedTips) {
        final all = [...sentTips, ...receivedTips];
        all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return all.take(30).toList();
      });
    });
  }
}
