import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../main.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';
import '../models/models.dart';

/// Age gate — collect birthdate for all users.
/// 18+ → can create or join family.
/// Under 18 → can only join family (must have invite code).
class AgeGateScreen extends ConsumerStatefulWidget {
  const AgeGateScreen({super.key});

  @override
  ConsumerState<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends ConsumerState<AgeGateScreen> {
  final _dayController = TextEditingController();
  final _monthController = TextEditingController();
  final _yearController = TextEditingController();
  final _dayFocus = FocusNode();
  final _monthFocus = FocusNode();
  final _yearFocus = FocusNode();

  String? _errorMessage;
  bool _isUnder18 = false;

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    _dayFocus.dispose();
    _monthFocus.dispose();
    _yearFocus.dispose();
    super.dispose();
  }

  DateTime? _getEnteredDate() {
    final day = int.tryParse(_dayController.text);
    final month = int.tryParse(_monthController.text);
    final year = int.tryParse(_yearController.text);
    if (day == null || month == null || year == null) return null;
    if (day < 1 || day > 31 || month < 1 || month > 12 || year < 1920) {
      return null;
    }
    try {
      final date = DateTime(year, month, day);
      if (date.day != day || date.month != month || date.year != year) {
        return null;
      }
      if (date.isAfter(DateTime.now())) return null;
      return date;
    } catch (_) {
      return null;
    }
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    return now.year -
        birthDate.year -
        (now.month < birthDate.month ||
                (now.month == birthDate.month && now.day < birthDate.day)
            ? 1
            : 0);
  }

  Future<void> _saveBirthDateAndVerify(DateTime birthDate) async {
    // Save age verified flag
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('age_verified', true);
    ref.read(ageVerifiedProvider.notifier).state = true;

    // Update user profile with birthdate
    final user = ref.read(authServiceProvider).currentUser;
    if (user != null) {
      final firestore = ref.read(firestoreServiceProvider);
      final profile = await firestore.getUserProfile(user.uid);
      if (profile != null) {
        await firestore.createUserProfile(profile.copyWith(
          birthDate: birthDate,
        ));
      } else {
        await firestore.createUserProfile(UserProfile(
          id: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? user.phoneNumber ?? '',
          birthDate: birthDate,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        ));
      }
    }
  }

  void _proceed() {
    final s = AppStrings.of(context);
    final selectedDate = _getEnteredDate();
    if (selectedDate == null) {
      setState(() => _errorMessage = s.invalidDateError);
      return;
    }

    final age = _calculateAge(selectedDate);

    if (age < 13) {
      // Under 13 — not allowed at all
      setState(() {
        _errorMessage = s.tooYoungError;
        _isUnder18 = false;
      });
      return;
    }

    if (age < 18) {
      // 13-17 — can only join with invite code
      setState(() {
        _isUnder18 = true;
        _errorMessage = null;
      });
      // Save birthdate but redirect to join family only
      _saveBirthDateAndVerify(selectedDate).then((_) {
        // Don't navigate yet — show the "join with invite" option
      });
      return;
    }

    // 18+ — full access
    _saveBirthDateAndVerify(selectedDate).then((_) {
      if (mounted) context.go(AppRoutes.createFamily);
    });
  }

  void _goToJoinFamily() {
    context.go(AppRoutes.joinFamily);
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hint,
    required int maxLength,
    FocusNode? nextFocus,
  }) {
    return SizedBox(
      width: maxLength == 4 ? 80 : 56,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          maxLength: maxLength,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: KibblyTheme.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: KibblyTheme.textLight,
            ),
            counterText: '',
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            filled: true,
            fillColor: const Color(0xFFF0F2F8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              borderSide: BorderSide(color: KibblyTheme.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              borderSide: BorderSide(color: KibblyTheme.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              borderSide:
                  const BorderSide(color: KibblyTheme.primary, width: 2),
            ),
          ),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) {
            if (value.length == maxLength && nextFocus != null) {
              nextFocus.requestFocus();
            }
            setState(() {
              _errorMessage = null;
              _isUnder18 = false;
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // Header
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: KibblyTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Center(
                  child: Text('🎂', style: TextStyle(fontSize: 40)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.ageGateTitle,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                s.ageGateSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: KibblyTheme.textSecondary,
                      height: 1.4,
                    ),
              ),

              const SizedBox(height: 40),

              // Date of birth input — DD / MM / YYYY
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
                  border: Border.all(color: KibblyTheme.divider),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.cake_rounded,
                            color: KibblyTheme.primary, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          s.dateOfBirth,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: KibblyTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildDateField(
                            controller: _dayController,
                            focusNode: _dayFocus,
                            hint: s.dateHintDD,
                            maxLength: 2,
                            nextFocus: _monthFocus,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '/',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w300,
                                color: KibblyTheme.textLight,
                              ),
                            ),
                          ),
                          _buildDateField(
                            controller: _monthController,
                            focusNode: _monthFocus,
                            hint: s.dateHintMM,
                            maxLength: 2,
                            nextFocus: _yearFocus,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '/',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w300,
                                color: KibblyTheme.textLight,
                              ),
                            ),
                          ),
                          _buildDateField(
                            controller: _yearController,
                            focusNode: _yearFocus,
                            hint: s.dateHintYYYY,
                            maxLength: 4,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Continue button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _proceed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KibblyTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        KibblyTheme.radiusFull,
                      ),
                    ),
                  ),
                  child: Text(
                    s.continueButton,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              // Error message
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: KibblyTheme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                    border: Border.all(
                      color: KibblyTheme.error.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      color: KibblyTheme.error,
                      height: 1.4,
                    ),
                  ),
                ),
              ],

              // Under 18 — join with invite code section
              if (_isUnder18) ...[
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: KibblyTheme.accentBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
                    border: Border.all(
                      color: KibblyTheme.accentBlue.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text('🎟️', style: TextStyle(fontSize: 36)),
                      const SizedBox(height: 12),
                      Text(
                        s.underageInviteOnly,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 14,
                          color: KibblyTheme.textPrimary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _goToJoinFamily,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: KibblyTheme.accentBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                KibblyTheme.radiusFull,
                              ),
                            ),
                          ),
                          child: Text(
                            s.underageJoinFamily,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
