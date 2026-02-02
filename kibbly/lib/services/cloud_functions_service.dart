import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service for calling Firebase Cloud Functions.
class CloudFunctionsService {
  final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'europe-west1');

  /// Look up a family by invite code (replaces direct Firestore query).
  Future<InviteCodeResult> lookupFamilyByInviteCode(String code) async {
    final callable = _functions.httpsCallable('lookupFamilyByInviteCode');
    final result = await callable.call({'inviteCode': code});
    final data = Map<String, dynamic>.from(result.data as Map);

    if (data['found'] == true) {
      return InviteCodeResult(
        found: true,
        familyId: data['familyId'] as String,
        familyName: data['familyName'] as String,
        memberCount: data['memberCount'] as int,
      );
    }
    return const InviteCodeResult(found: false);
  }

  /// Delete the current user's account completely.
  Future<void> deleteAccount() async {
    final callable = _functions.httpsCallable('deleteUserAccount');
    await callable.call();
  }

  /// Leave the current family.
  Future<void> leaveFamily() async {
    final callable = _functions.httpsCallable('leaveFamily');
    await callable.call();
  }

  /// Delete a family (admin only).
  Future<void> deleteFamily(String familyId) async {
    final callable = _functions.httpsCallable('deleteFamily');
    await callable.call({'familyId': familyId});
  }
}

/// Result of an invite code lookup.
class InviteCodeResult {
  final bool found;
  final String? familyId;
  final String? familyName;
  final int? memberCount;

  const InviteCodeResult({
    required this.found,
    this.familyId,
    this.familyName,
    this.memberCount,
  });
}

/// Provider for CloudFunctionsService.
final cloudFunctionsServiceProvider = Provider<CloudFunctionsService>((ref) {
  return CloudFunctionsService();
});
