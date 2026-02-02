import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

/// Handles Firebase Authentication (Phone-first, MVP)
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Current authenticated user
  User? get currentUser => _auth.currentUser;

  /// Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─── Phone Auth ─────────────────────────────────────────────

  /// Stores the verification ID from phone auth flow
  String? _verificationId;
  int? _resendToken;

  /// Start phone number verification
  Future<PhoneAuthResult> verifyPhoneNumber(String phoneNumber) async {
    final completer = Completer<PhoneAuthResult>();

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          final userCredential = await _auth.signInWithCredential(credential);
          if (!completer.isCompleted) {
            completer.complete(PhoneAuthResult(
              type: PhoneAuthResultType.autoVerified,
              user: userCredential.user,
            ));
          }
        } catch (e) {
          if (!completer.isCompleted) {
            completer.complete(PhoneAuthResult(
              type: PhoneAuthResultType.error,
              error: e.toString(),
            ));
          }
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.complete(PhoneAuthResult(
            type: PhoneAuthResultType.error,
            error: _friendlyPhoneAuthError(e),
          ));
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        if (!completer.isCompleted) {
          completer.complete(PhoneAuthResult(
            type: PhoneAuthResultType.codeSent,
          ));
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
      forceResendingToken: _resendToken,
    );

    return completer.future;
  }

  /// Verify the SMS code entered by the user
  Future<User?> verifySmsCode(String smsCode) async {
    if (_verificationId == null) {
      throw Exception('No verification in progress. Request a code first.');
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: smsCode,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    return userCredential.user;
  }

  /// Get a friendly error message for phone auth failures
  String _friendlyPhoneAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'That phone number doesn\'t look right. Please check and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a bit and try again.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'app-not-authorized':
        return 'This app is not authorized for phone authentication.';
      case 'captcha-check-failed':
        return 'Security check failed. Please try again.';
      default:
        return e.message ?? 'Something went wrong. Please try again.';
    }
  }

  // ─── General ────────────────────────────────────────────────

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Update display name
  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
  }
}

// ─── Phone Auth Result ──────────────────────────────────────────

enum PhoneAuthResultType {
  codeSent,
  autoVerified,
  error,
}

class PhoneAuthResult {
  final PhoneAuthResultType type;
  final User? user;
  final String? error;

  PhoneAuthResult({
    required this.type,
    this.user,
    this.error,
  });
}
