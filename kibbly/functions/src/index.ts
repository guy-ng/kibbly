import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();
const db = admin.firestore();

// ─── Valid task status transitions ─────────────────────────────
const VALID_TRANSITIONS: Record<string, string[]> = {
  available: ["claimed"],
  claimed: ["available", "pendingApproval", "approved"],
  pendingApproval: ["approved", "rejected"],
  rejected: ["claimed", "available"],
  approved: [], // terminal state
};

// ═══════════════════════════════════════════════════════════════
// 1. onTaskStatusChange — validate transitions, award points/XP
// ═══════════════════════════════════════════════════════════════
export const onTaskStatusChange = functions
  .region("europe-west1")
  .firestore.document("tasks/{taskId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (!before || !after) return;

    const oldStatus: string = before.status;
    const newStatus: string = after.status;

    // No status change — nothing to do
    if (oldStatus === newStatus) return;

    // Validate transition
    const allowed = VALID_TRANSITIONS[oldStatus] || [];
    if (!allowed.includes(newStatus)) {
      // Revert invalid transition
      functions.logger.warn(
        `Invalid status transition: ${oldStatus} → ${newStatus} for task ${context.params.taskId}`
      );
      await change.after.ref.update({ status: oldStatus });
      return;
    }

    // Prevent points from being changed after creation
    if (before.points !== after.points) {
      functions.logger.warn(
        `Points changed on task ${context.params.taskId}: ${before.points} → ${after.points}`
      );
      await change.after.ref.update({ points: before.points });
      return;
    }

    // Award points + XP when task is approved
    if (newStatus === "approved" && oldStatus !== "approved") {
      const claimedById = after.claimedById;
      const familyId = after.familyId;
      const points = after.points || 0;

      if (!claimedById || !familyId || points <= 0) return;

      // Find the member doc for the user who completed the task
      const memberSnap = await db
        .collection("members")
        .where("familyId", "==", familyId)
        .where("userId", "==", claimedById)
        .limit(1)
        .get();

      if (memberSnap.empty) {
        functions.logger.warn(
          `No member found for userId=${claimedById} in family=${familyId}`
        );
        return;
      }

      const memberDoc = memberSnap.docs[0];
      const memberData = memberDoc.data();

      // Calculate new XP and level
      const newTotalXp = (memberData.totalXp || 0) + points;
      const newWallet = (memberData.walletBalance || 0) + points;
      const newWeeklyPoints = (memberData.weeklyPoints || 0) + points;
      const newLevel = calculateLevel(newTotalXp);

      await memberDoc.ref.update({
        totalXp: admin.firestore.FieldValue.increment(points),
        walletBalance: admin.firestore.FieldValue.increment(points),
        weeklyPoints: admin.firestore.FieldValue.increment(points),
        level: newLevel,
      });

      functions.logger.info(
        `Awarded ${points} pts/XP to member ${memberDoc.id} (user: ${claimedById}). ` +
        `New XP: ${newTotalXp}, Wallet: ${newWallet}, Weekly: ${newWeeklyPoints}, Level: ${newLevel}`
      );
    }
  });

// ═══════════════════════════════════════════════════════════════
// 2. onRedemptionCreate — verify balance, deduct atomically
// ═══════════════════════════════════════════════════════════════
export const onRedemptionCreate = functions
  .region("europe-west1")
  .firestore.document("redemptions/{redemptionId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    const { memberId, familyId, rewardId, pointsSpent } = data;

    if (!memberId || !familyId || !rewardId) {
      await snap.ref.update({ status: "rejected", adminNote: "Missing required fields" });
      return;
    }

    // Verify the reward exists and cost matches
    const rewardDoc = await db.collection("rewards").doc(rewardId).get();
    if (!rewardDoc.exists) {
      await snap.ref.update({ status: "rejected", adminNote: "Reward not found" });
      return;
    }

    const reward = rewardDoc.data()!;
    if (reward.familyId !== familyId) {
      await snap.ref.update({ status: "rejected", adminNote: "Reward not in this family" });
      return;
    }

    // Verify pointsSpent matches actual reward cost
    if (pointsSpent !== reward.cost) {
      functions.logger.warn(
        `Redemption ${context.params.redemptionId}: pointsSpent (${pointsSpent}) !== reward cost (${reward.cost})`
      );
      await snap.ref.update({ status: "rejected", adminNote: "Points mismatch" });
      return;
    }

    // Find member doc
    const memberDoc = await db.collection("members").doc(memberId).get();
    if (!memberDoc.exists) {
      await snap.ref.update({ status: "rejected", adminNote: "Member not found" });
      return;
    }

    const member = memberDoc.data()!;
    if (member.familyId !== familyId) {
      await snap.ref.update({ status: "rejected", adminNote: "Member not in this family" });
      return;
    }

    // Atomic balance check + deduction via transaction
    try {
      await db.runTransaction(async (txn) => {
        const freshMember = await txn.get(memberDoc.ref);
        const balance = freshMember.data()?.walletBalance || 0;

        if (balance < pointsSpent) {
          throw new Error("Insufficient balance");
        }

        txn.update(memberDoc.ref, {
          walletBalance: admin.firestore.FieldValue.increment(-pointsSpent),
        });
      });

      functions.logger.info(
        `Redemption ${context.params.redemptionId}: deducted ${pointsSpent} from member ${memberId}`
      );
    } catch (err) {
      functions.logger.warn(
        `Redemption ${context.params.redemptionId} failed: ${err}`
      );
      await snap.ref.update({
        status: "rejected",
        adminNote: "Insufficient balance",
      });
    }
  });

// ═══════════════════════════════════════════════════════════════
// 3. onMemberCreate — enforce role assignment
// ═══════════════════════════════════════════════════════════════
export const onMemberCreate = functions
  .region("europe-west1")
  .firestore.document("members/{memberId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    const { familyId, role } = data;

    if (!familyId) {
      functions.logger.warn(`Member ${context.params.memberId} created without familyId`);
      return;
    }

    // Check if this is the first member in the family
    const existingMembers = await db
      .collection("members")
      .where("familyId", "==", familyId)
      .get();

    // Only 1 member (this one) — they should be admin
    if (existingMembers.size <= 1) {
      if (role !== "admin") {
        await snap.ref.update({ role: "admin" });
        functions.logger.info(
          `Set first member ${context.params.memberId} as admin for family ${familyId}`
        );
      }
    } else {
      // Not the first member — never allow client to set admin
      if (role === "admin") {
        await snap.ref.update({ role: "member" });
        functions.logger.warn(
          `Blocked admin role for non-first member ${context.params.memberId} in family ${familyId}`
        );
      }
    }
  });

// ═══════════════════════════════════════════════════════════════
// 4. onAchievementCreate — validate criteria
// ═══════════════════════════════════════════════════════════════
export const onAchievementCreate = functions
  .region("europe-west1")
  .firestore.document("memberAchievements/{achievementId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    const { memberId, achievementId } = data;

    if (!memberId || !achievementId) {
      functions.logger.warn(
        `Achievement ${context.params.achievementId} missing memberId or achievementId`
      );
      await snap.ref.delete();
      return;
    }

    // Check member exists
    const memberDoc = await db.collection("members").doc(memberId).get();
    if (!memberDoc.exists) {
      functions.logger.warn(`Achievement for non-existent member ${memberId}`);
      await snap.ref.delete();
      return;
    }

    // Prevent duplicate achievements
    const existing = await db
      .collection("memberAchievements")
      .where("memberId", "==", memberId)
      .where("achievementId", "==", achievementId)
      .get();

    // If more than 1 (including this one), delete the duplicate
    if (existing.size > 1) {
      functions.logger.warn(
        `Duplicate achievement ${achievementId} for member ${memberId} — removing`
      );
      await snap.ref.delete();
      return;
    }

    // Validate specific achievement criteria
    const memberData = memberDoc.data()!;
    const familyId = memberData.familyId;
    let valid = false;

    switch (achievementId) {
      case "first_steps": {
        // Check if member has at least 1 completed task
        const tasks = await db
          .collection("tasks")
          .where("familyId", "==", familyId)
          .where("claimedById", "==", memberData.userId)
          .where("status", "==", "approved")
          .limit(1)
          .get();
        valid = !tasks.empty;
        break;
      }
      case "iron_streak": {
        valid = (memberData.currentStreak || 0) >= 7;
        break;
      }
      case "diamond_streak": {
        valid = (memberData.longestStreak || 0) >= 30;
        break;
      }
      default:
        // For unrecognized achievements, allow (custom achievements)
        valid = true;
        break;
    }

    if (!valid) {
      functions.logger.warn(
        `Achievement ${achievementId} criteria not met for member ${memberId}`
      );
      await snap.ref.delete();
    } else {
      functions.logger.info(
        `Achievement ${achievementId} validated for member ${memberId}`
      );
    }
  });

// ═══════════════════════════════════════════════════════════════
// 5. lookupFamilyByInviteCode — secure invite code lookup
// ═══════════════════════════════════════════════════════════════
export const lookupFamilyByInviteCode = functions
  .region("europe-west1")
  .https.onCall(async (data, context) => {
    // Must be authenticated
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Must be authenticated to look up invite codes."
      );
    }

    const inviteCode = data?.inviteCode;
    if (!inviteCode || typeof inviteCode !== "string" || inviteCode.length !== 6) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Invite code must be a 6-character string."
      );
    }

    const querySnap = await db
      .collection("families")
      .where("inviteCode", "==", inviteCode.toUpperCase())
      .limit(1)
      .get();

    if (querySnap.empty) {
      return { found: false };
    }

    const familyDoc = querySnap.docs[0];
    const familyData = familyDoc.data();

    return {
      found: true,
      familyId: familyDoc.id,
      familyName: familyData.name,
      memberCount: (familyData.memberIds || []).length,
    };
  });

// ═══════════════════════════════════════════════════════════════
// 6. deleteUserAccount — complete account deletion
// ═══════════════════════════════════════════════════════════════
export const deleteUserAccount = functions
  .region("europe-west1")
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Must be authenticated."
      );
    }

    const uid = context.auth.uid;

    try {
      // 1. Delete member docs where userId matches
      const memberSnap = await db
        .collection("members")
        .where("userId", "==", uid)
        .get();
      const batch = db.batch();
      memberSnap.docs.forEach((doc) => batch.delete(doc.ref));

      // 2. Delete user profile doc
      batch.delete(db.collection("users").doc(uid));

      await batch.commit();

      // 3. Delete avatar files
      const bucket = admin.storage().bucket();
      try {
        await bucket.deleteFiles({ prefix: `avatars/${uid}/` });
      } catch (e) {
        functions.logger.warn(`Could not delete avatars for ${uid}: ${e}`);
      }

      // 4. Delete Firebase Auth user
      await admin.auth().deleteUser(uid);

      functions.logger.info(`Account deleted for user ${uid}`);
      return { success: true };
    } catch (err) {
      functions.logger.error(`Failed to delete account for ${uid}: ${err}`);
      throw new functions.https.HttpsError(
        "internal",
        "Failed to delete account."
      );
    }
  });

// ═══════════════════════════════════════════════════════════════
// 7. leaveFamily — remove member, clean up references
// ═══════════════════════════════════════════════════════════════
export const leaveFamily = functions
  .region("europe-west1")
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError("unauthenticated", "Must be authenticated.");
    }

    const uid = context.auth.uid;

    // Get user profile
    const userDoc = await db.collection("users").doc(uid).get();
    if (!userDoc.exists) {
      throw new functions.https.HttpsError("not-found", "User profile not found.");
    }

    const userData = userDoc.data()!;
    const familyId = userData.familyId;
    const memberId = userData.memberId;

    if (!familyId) {
      throw new functions.https.HttpsError("failed-precondition", "Not in a family.");
    }

    // Check if user is admin — admins can't leave (must delete family or transfer)
    const familyDoc = await db.collection("families").doc(familyId).get();
    if (familyDoc.exists && familyDoc.data()?.adminId === uid) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "Admins cannot leave. Transfer admin role or delete the family."
      );
    }

    const batch = db.batch();

    // Remove member doc
    if (memberId) {
      batch.delete(db.collection("members").doc(memberId));
    }

    // Remove userId from family memberIds
    if (familyDoc.exists) {
      batch.update(familyDoc.ref, {
        memberIds: admin.firestore.FieldValue.arrayRemove(uid),
      });
    }

    // Clear user's family reference
    batch.update(userDoc.ref, {
      familyId: admin.firestore.FieldValue.delete(),
      memberId: admin.firestore.FieldValue.delete(),
    });

    await batch.commit();

    functions.logger.info(`User ${uid} left family ${familyId}`);
    return { success: true };
  });

// ═══════════════════════════════════════════════════════════════
// 8. deleteFamily — admin only, remove all family data
// ═══════════════════════════════════════════════════════════════
export const deleteFamily = functions
  .region("europe-west1")
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError("unauthenticated", "Must be authenticated.");
    }

    const uid = context.auth.uid;
    const familyId = data?.familyId;

    if (!familyId) {
      throw new functions.https.HttpsError("invalid-argument", "familyId required.");
    }

    // Verify caller is admin
    const familyDoc = await db.collection("families").doc(familyId).get();
    if (!familyDoc.exists) {
      throw new functions.https.HttpsError("not-found", "Family not found.");
    }

    if (familyDoc.data()?.adminId !== uid) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Only the family admin can delete the family."
      );
    }

    // Delete all subcollections/related docs
    const collections = ["members", "tasks", "rewards", "redemptions", "tips", "memberAchievements"];

    for (const col of collections) {
      const snap = await db.collection(col).where("familyId", "==", familyId).get();
      const batch = db.batch();
      snap.docs.forEach((doc) => batch.delete(doc.ref));
      await batch.commit();
    }

    // Clear familyId from all user profiles that reference this family
    const usersSnap = await db.collection("users").where("familyId", "==", familyId).get();
    const userBatch = db.batch();
    usersSnap.docs.forEach((doc) => {
      userBatch.update(doc.ref, {
        familyId: admin.firestore.FieldValue.delete(),
        memberId: admin.firestore.FieldValue.delete(),
      });
    });
    await userBatch.commit();

    // Delete family doc
    await familyDoc.ref.delete();

    // Delete family storage
    const bucket = admin.storage().bucket();
    try {
      await bucket.deleteFiles({ prefix: `families/${familyId}/` });
      await bucket.deleteFiles({ prefix: `proofs/${familyId}/` });
    } catch (e) {
      functions.logger.warn(`Could not delete storage for family ${familyId}: ${e}`);
    }

    functions.logger.info(`Family ${familyId} deleted by admin ${uid}`);
    return { success: true };
  });

// ═══════════════════════════════════════════════════════════════
// 9. setFamilyClaim — set custom claims when user joins/leaves family
//    (used by storage rules to scope family data)
// ═══════════════════════════════════════════════════════════════
export const setFamilyClaim = functions
  .region("europe-west1")
  .firestore.document("users/{userId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    const uid = context.params.userId;

    const oldFamilyId = before?.familyId || null;
    const newFamilyId = after?.familyId || null;

    if (oldFamilyId !== newFamilyId) {
      try {
        if (newFamilyId) {
          await admin.auth().setCustomUserClaims(uid, { familyId: newFamilyId });
          functions.logger.info(`Set familyId claim for user ${uid}: ${newFamilyId}`);
        } else {
          await admin.auth().setCustomUserClaims(uid, { familyId: null });
          functions.logger.info(`Cleared familyId claim for user ${uid}`);
        }
      } catch (e) {
        functions.logger.error(`Failed to set custom claims for ${uid}: ${e}`);
      }
    }
  });

// ═══════════════════════════════════════════════════════════════
// 10. onTipCreate — validate & atomically transfer wallet balances
// ═══════════════════════════════════════════════════════════════
export const onTipCreate = functions
  .region("europe-west1")
  .firestore.document("tips/{tipId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    const { familyId, senderId, receiverId, amount } = data;

    if (!familyId || !senderId || !receiverId || !amount || amount <= 0) {
      await snap.ref.update({ status: "rejected", reason: "Missing or invalid fields" });
      return;
    }

    if (senderId === receiverId) {
      await snap.ref.update({ status: "rejected", reason: "Cannot tip yourself" });
      return;
    }

    // Find sender and receiver member docs
    const senderQuery = await db
      .collection("members")
      .where("familyId", "==", familyId)
      .where("userId", "==", senderId)
      .limit(1)
      .get();

    const receiverQuery = await db
      .collection("members")
      .where("familyId", "==", familyId)
      .where("userId", "==", receiverId)
      .limit(1)
      .get();

    if (senderQuery.empty || receiverQuery.empty) {
      await snap.ref.update({ status: "rejected", reason: "Sender or receiver not found" });
      return;
    }

    const senderRef = senderQuery.docs[0].ref;
    const receiverRef = receiverQuery.docs[0].ref;

    try {
      await db.runTransaction(async (txn) => {
        const senderSnap = await txn.get(senderRef);
        const senderBalance = senderSnap.data()?.walletBalance || 0;

        if (senderBalance < amount) {
          throw new Error("Insufficient balance");
        }

        txn.update(senderRef, {
          walletBalance: admin.firestore.FieldValue.increment(-amount),
        });
        txn.update(receiverRef, {
          walletBalance: admin.firestore.FieldValue.increment(amount),
        });
        txn.update(snap.ref, { status: "completed" });
      });

      functions.logger.info(
        `Tip ${context.params.tipId}: ${amount} pts from ${senderId} to ${receiverId}`
      );
    } catch (err) {
      functions.logger.warn(`Tip ${context.params.tipId} failed: ${err}`);
      await snap.ref.update({ status: "rejected", reason: "Insufficient balance" });
    }
  });

// ═══════════════════════════════════════════════════════════════
// HELPERS
// ═══════════════════════════════════════════════════════════════

function calculateLevel(totalXp: number): number {
  const thresholds = [0, 0, 100, 300, 600, 1000, 1500, 2500, 4000];
  let level = 1;
  for (let i = 2; i < thresholds.length; i++) {
    if (totalXp >= thresholds[i]) {
      level = i;
    } else {
      break;
    }
  }
  // Beyond level 8
  if (totalXp >= 4000) {
    level = 8 + Math.floor((totalXp - 4000) / 2000);
  }
  return Math.max(1, level);
}
