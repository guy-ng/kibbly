import 'dart:io';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:firebase_auth/firebase_auth.dart';
import '../services/services.dart';
import '../models/models.dart';

// ─── Services ──────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// ─── Auth State ────────────────────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ─── User Profile ──────────────────────────────────────────────

final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.watch(firestoreServiceProvider).userProfileStream(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

// ─── Family ────────────────────────────────────────────────────

final currentFamilyProvider = StreamProvider<Family?>((ref) {
  final profile = ref.watch(userProfileProvider);
  return profile.when(
    data: (p) {
      if (p?.familyId == null) return Stream.value(null);
      return ref.watch(firestoreServiceProvider).familyStream(p!.familyId!);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

// ─── Family Members ────────────────────────────────────────────

final familyMembersProvider = StreamProvider<List<Member>>((ref) {
  final family = ref.watch(currentFamilyProvider);
  return family.when(
    data: (f) {
      if (f == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).familyMembersStream(f.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Current Member ────────────────────────────────────────────

/// The current user's Member record in their family.
/// Derived from userProfile (which has memberId) + familyMembers stream.
final currentMemberProvider = StreamProvider<Member?>((ref) {
  final profile = ref.watch(userProfileProvider);
  return profile.when(
    data: (p) {
      if (p?.familyId == null || p?.memberId == null) {
        return Stream.value(null);
      }
      // Get all family members and find the current user's record
      return ref
          .watch(firestoreServiceProvider)
          .familyMembersStream(p!.familyId!)
          .map((members) {
        try {
          return members.firstWhere((m) => m.id == p.memberId);
        } catch (_) {
          return null;
        }
      });
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

// ─── Act As (Member Switcher) ──────────────────────────────

/// The member the admin is currently acting as (null = acting as self)
final actingAsMemberProvider = StateProvider<Member?>((ref) => null);

/// The effective member — either the "acting as" member or the current user
final effectiveMemberProvider = Provider<AsyncValue<Member?>>((ref) {
  final actingAs = ref.watch(actingAsMemberProvider);
  if (actingAs != null) return AsyncValue.data(actingAs);
  return ref.watch(currentMemberProvider);
});

// ─── Tasks ─────────────────────────────────────────────────────

final familyTasksProvider = StreamProvider<List<Task>>((ref) {
  final family = ref.watch(currentFamilyProvider);
  return family.when(
    data: (f) {
      if (f == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).familyTasksStream(f.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

final todayTasksProvider = StreamProvider<List<Task>>((ref) {
  final family = ref.watch(currentFamilyProvider);
  return family.when(
    data: (f) {
      if (f == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).todayTasksStream(f.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Rewards ───────────────────────────────────────────────────

final familyRewardsProvider = StreamProvider<List<Reward>>((ref) {
  final family = ref.watch(currentFamilyProvider);
  return family.when(
    data: (f) {
      if (f == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).familyRewardsStream(f.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Off Day Entries ───────────────────────────────────────────

/// All off day entries for the current family
final familyOffDayEntriesProvider = StreamProvider<List<OffDayEntry>>((ref) {
  final family = ref.watch(currentFamilyProvider);
  return family.when(
    data: (f) {
      if (f == null) return Stream.value([]);
      return ref
          .watch(firestoreServiceProvider)
          .familyOffDayEntriesStream(f.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

/// Pending off day entries for the family (admin view)
final pendingOffDayEntriesProvider = StreamProvider<List<OffDayEntry>>((ref) {
  final family = ref.watch(currentFamilyProvider);
  return family.when(
    data: (f) {
      if (f == null) return Stream.value([]);
      return ref
          .watch(firestoreServiceProvider)
          .pendingOffDayEntriesStream(f.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Tips ──────────────────────────────────────────────────

final memberTipsProvider = StreamProvider<List<Tip>>((ref) {
  final family = ref.watch(currentFamilyProvider);
  final member = ref.watch(currentMemberProvider);
  return family.when(
    data: (f) {
      if (f == null) return Stream.value([]);
      return member.when(
        data: (m) {
          if (m == null) return Stream.value([]);
          return ref.watch(firestoreServiceProvider).memberTipsStream(f.id, m.userId);
        },
        loading: () => Stream.value([]),
        error: (_, __) => Stream.value([]),
      );
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Member Achievements ───────────────────────────────────────

final memberAchievementsProvider = StreamProvider<List<MemberAchievement>>((ref) {
  final member = ref.watch(currentMemberProvider);
  return member.when(
    data: (m) {
      if (m == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).memberAchievementsStream(m.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Pending Redemptions (Admin) ───────────────────────────────

final pendingRedemptionsProvider = StreamProvider<List<Redemption>>((ref) {
  final family = ref.watch(currentFamilyProvider);
  return family.when(
    data: (f) {
      if (f == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).pendingRedemptionsStream(f.id);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Phone Auth State ──────────────────────────────────────────

/// Notifier for managing phone authentication flow state
class PhoneAuthNotifier extends StateNotifier<PhoneAuthState> {
  final AuthService _authService;

  PhoneAuthNotifier(this._authService) : super(const PhoneAuthState());

  /// Send verification code to phone number
  Future<void> sendCode(String phoneNumber) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      phoneNumber: phoneNumber,
    );

    try {
      final result = await _authService.verifyPhoneNumber(phoneNumber);

      switch (result.type) {
        case PhoneAuthResultType.codeSent:
          state = state.copyWith(
            isLoading: false,
            codeSent: true,
          );
          break;
        case PhoneAuthResultType.autoVerified:
          state = state.copyWith(
            isLoading: false,
            isVerified: true,
            user: result.user,
          );
          break;
        case PhoneAuthResultType.error:
          state = state.copyWith(
            isLoading: false,
            error: result.error,
          );
          break;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Something went wrong. Please try again.',
      );
    }
  }

  /// Verify the SMS code
  Future<void> verifyCode(String code) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = await _authService.verifySmsCode(code);
      state = state.copyWith(
        isLoading: false,
        isVerified: true,
        user: user,
      );
    } on FirebaseAuthException catch (e) {
      String errorMsg;
      switch (e.code) {
        case 'invalid-verification-code':
          errorMsg = 'That code doesn\'t look right. Please try again.';
          break;
        case 'session-expired':
          errorMsg = 'The code has expired. Please request a new one.';
          break;
        default:
          errorMsg = e.message ?? 'Verification failed. Please try again.';
      }
      state = state.copyWith(isLoading: false, error: errorMsg);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Verification failed. Please try again.',
      );
    }
  }

  /// Reset the auth flow
  void reset() {
    state = const PhoneAuthState();
  }
}

/// State for phone authentication flow
class PhoneAuthState {
  final bool isLoading;
  final bool codeSent;
  final bool isVerified;
  final String? phoneNumber;
  final String? error;
  final User? user;

  const PhoneAuthState({
    this.isLoading = false,
    this.codeSent = false,
    this.isVerified = false,
    this.phoneNumber,
    this.error,
    this.user,
  });

  PhoneAuthState copyWith({
    bool? isLoading,
    bool? codeSent,
    bool? isVerified,
    String? phoneNumber,
    String? error,
    User? user,
  }) {
    return PhoneAuthState(
      isLoading: isLoading ?? this.isLoading,
      codeSent: codeSent ?? this.codeSent,
      isVerified: isVerified ?? this.isVerified,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      error: error,
      user: user ?? this.user,
    );
  }
}

final phoneAuthProvider =
    StateNotifierProvider<PhoneAuthNotifier, PhoneAuthState>((ref) {
  return PhoneAuthNotifier(ref.watch(authServiceProvider));
});

// ─── Family Setup State ────────────────────────────────────────

/// Notifier for family creation / join flow
class FamilySetupNotifier extends StateNotifier<FamilySetupState> {
  final FirestoreService _firestoreService;
  final AuthService _authService;
  final CloudFunctionsService _cloudFunctions;
  final StorageService _storageService;

  FamilySetupNotifier(this._firestoreService, this._authService, this._cloudFunctions, this._storageService)
      : super(const FamilySetupState());

  /// Create a new family
  Future<void> createFamily(String name, {File? photo}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Not authenticated');

      final inviteCode =
          _generateInviteCode(); // Import helpers or inline

      final family = Family(
        id: '', // Will be set by Firestore
        name: name,
        adminId: user.uid,
        inviteCode: inviteCode,
        memberIds: [user.uid],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final familyId = await _firestoreService.createFamily(family);

      // Upload family photo if provided
      String? photoUrl;
      if (photo != null) {
        photoUrl = await _storageService.uploadFamilyPhoto(
          file: photo,
          familyId: familyId,
        );
        if (photoUrl != null) {
          // Update family doc with photo URL
          final createdFamily = await _firestoreService.getFamily(familyId);
          if (createdFamily != null) {
            await _firestoreService.updateFamily(
              createdFamily.copyWith(photoUrl: photoUrl),
            );
          }
        }
      }

      // Create a member record — role set to 'member' here;
      // the onMemberCreate Cloud Function promotes the first member to admin.
      final member = Member(
        id: '',
        familyId: familyId,
        userId: user.uid,
        displayName: user.displayName ?? user.phoneNumber ?? 'Admin',
        role: MemberRole.member,
        joinedAt: DateTime.now(),
      );
      final memberId = await _firestoreService.addMember(member);

      // Get or create user profile & link family
      final existingProfile =
          await _firestoreService.getUserProfile(user.uid);
      if (existingProfile != null) {
        await _firestoreService.createUserProfile(existingProfile.copyWith(
          familyId: familyId,
          memberId: memberId,
        ));
      } else {
        await _firestoreService.createUserProfile(UserProfile(
          id: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? user.phoneNumber ?? '',
          familyId: familyId,
          memberId: memberId,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        ));
      }

      state = state.copyWith(
        isLoading: false,
        familyId: familyId,
        inviteCode: inviteCode,
        familyName: name,
        isComplete: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create family. Please try again.',
      );
    }
  }

  /// Look up a family by invite code (via Cloud Function)
  Future<void> lookupFamily(String code) async {
    state = state.copyWith(isLoading: true, error: null, previewFamily: null);
    try {
      final result = await _cloudFunctions.lookupFamilyByInviteCode(code.toUpperCase());
      if (!result.found) {
        state = state.copyWith(
          isLoading: false,
          error: 'No family found with that code. Double check and try again!',
        );
        return;
      }
      // Create a preview Family object from the Cloud Function result
      final previewFamily = Family(
        id: result.familyId!,
        name: result.familyName!,
        adminId: '',
        inviteCode: code.toUpperCase(),
        memberIds: List.generate(result.memberCount ?? 0, (_) => ''),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      state = state.copyWith(
        isLoading: false,
        previewFamily: previewFamily,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Something went wrong. Please try again.',
      );
    }
  }

  /// Join a family by invite code (lookup via Cloud Function)
  Future<void> joinFamily(String code) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Not authenticated');

      // Use Cloud Function for secure invite code lookup
      final result = await _cloudFunctions.lookupFamilyByInviteCode(code.toUpperCase());
      if (!result.found || result.familyId == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Invalid invite code.',
        );
        return;
      }

      // Fetch the full family doc now that we have the ID
      final family = await _firestoreService.getFamily(result.familyId!);
      if (family == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Family not found.',
        );
        return;
      }

      // Create a member record
      final member = Member(
        id: '',
        familyId: family.id,
        userId: user.uid,
        displayName: user.displayName ?? user.phoneNumber ?? 'Member',
        role: MemberRole.member,
        joinedAt: DateTime.now(),
      );
      final memberId = await _firestoreService.addMember(member);

      // Link user profile to family
      final existingProfile =
          await _firestoreService.getUserProfile(user.uid);
      if (existingProfile != null) {
        await _firestoreService.createUserProfile(existingProfile.copyWith(
          familyId: family.id,
          memberId: memberId,
        ));
      } else {
        await _firestoreService.createUserProfile(UserProfile(
          id: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? user.phoneNumber ?? '',
          familyId: family.id,
          memberId: memberId,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        ));
      }

      state = state.copyWith(
        isLoading: false,
        familyId: family.id,
        familyName: family.name,
        inviteCode: family.inviteCode,
        isComplete: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to join family. Please try again.',
      );
    }
  }

  /// Reset state
  void reset() {
    state = const FamilySetupState();
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }
}

class FamilySetupState {
  final bool isLoading;
  final String? error;
  final String? familyId;
  final String? familyName;
  final String? inviteCode;
  final Family? previewFamily;
  final bool isComplete;

  const FamilySetupState({
    this.isLoading = false,
    this.error,
    this.familyId,
    this.familyName,
    this.inviteCode,
    this.previewFamily,
    this.isComplete = false,
  });

  FamilySetupState copyWith({
    bool? isLoading,
    String? error,
    String? familyId,
    String? familyName,
    String? inviteCode,
    Family? previewFamily,
    bool? isComplete,
  }) {
    return FamilySetupState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      familyId: familyId ?? this.familyId,
      familyName: familyName ?? this.familyName,
      inviteCode: inviteCode ?? this.inviteCode,
      previewFamily: previewFamily ?? this.previewFamily,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

final familySetupProvider =
    StateNotifierProvider<FamilySetupNotifier, FamilySetupState>((ref) {
  return FamilySetupNotifier(
    ref.watch(firestoreServiceProvider),
    ref.watch(authServiceProvider),
    ref.watch(cloudFunctionsServiceProvider),
    ref.watch(storageServiceProvider),
  );
});
