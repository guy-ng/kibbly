import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen>
    with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _phoneFocus = FocusNode();
  final _codeFocus = FocusNode();

  String _selectedCountryCode = '+972';
  String _selectedCountryFlag = '🇮🇱';

  static const _countryCodes = [
    {'code': '+972', 'flag': '🇮🇱', 'name': 'Israel'},
    {'code': '+1', 'flag': '🇺🇸', 'name': 'United States'},
    {'code': '+44', 'flag': '🇬🇧', 'name': 'United Kingdom'},
    {'code': '+49', 'flag': '🇩🇪', 'name': 'Germany'},
    {'code': '+33', 'flag': '🇫🇷', 'name': 'France'},
    {'code': '+61', 'flag': '🇦🇺', 'name': 'Australia'},
    {'code': '+91', 'flag': '🇮🇳', 'name': 'India'},
    {'code': '+55', 'flag': '🇧🇷', 'name': 'Brazil'},
    {'code': '+81', 'flag': '🇯🇵', 'name': 'Japan'},
    {'code': '+82', 'flag': '🇰🇷', 'name': 'South Korea'},
    {'code': '+7', 'flag': '🇷🇺', 'name': 'Russia'},
    {'code': '+86', 'flag': '🇨🇳', 'name': 'China'},
    {'code': '+34', 'flag': '🇪🇸', 'name': 'Spain'},
    {'code': '+39', 'flag': '🇮🇹', 'name': 'Italy'},
    {'code': '+31', 'flag': '🇳🇱', 'name': 'Netherlands'},
    {'code': '+46', 'flag': '🇸🇪', 'name': 'Sweden'},
    {'code': '+47', 'flag': '🇳🇴', 'name': 'Norway'},
    {'code': '+971', 'flag': '🇦🇪', 'name': 'UAE'},
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _phoneFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _sendCode() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showError(AppStrings.of(context).pleaseEnterPhone);
      return;
    }

    final fullNumber = '$_selectedCountryCode$phone';
    ref.read(phoneAuthProvider.notifier).sendCode(fullNumber);
  }

  void _verifyCode() {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      _showError(AppStrings.of(context).pleaseEnterCode);
      return;
    }
    ref.read(phoneAuthProvider.notifier).verifyCode(code);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Text('😅 ', style: TextStyle(fontSize: 18)),
            Expanded(
              child: Text(message,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        backgroundColor: KibblyTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        ),
      ),
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.85,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KibblyTheme.textLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    AppStrings.of(context).chooseCountry,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: _countryCodes.length,
                    itemBuilder: (context, index) {
                      final country = _countryCodes[index];
                      final isSelected =
                          country['code'] == _selectedCountryCode;
                      return ListTile(
                        leading: Text(
                          country['flag']!,
                          style: const TextStyle(fontSize: 28),
                        ),
                        title: Text(
                          country['name']!,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        trailing: Text(
                          country['code']!,
                          style: TextStyle(
                            color: KibblyTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: isSelected,
                        selectedTileColor:
                            KibblyTheme.primary.withOpacity(0.08),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(KibblyTheme.radiusMd),
                        ),
                        onTap: () {
                          setState(() {
                            _selectedCountryCode = country['code']!;
                            _selectedCountryFlag = country['flag']!;
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(phoneAuthProvider);

    // Navigate when verified
    ref.listen<PhoneAuthState>(phoneAuthProvider, (prev, next) {
      if (next.isVerified && !(prev?.isVerified ?? false)) {
        // Check if user has a profile/family
        _onAuthSuccess();
      }
      if (next.error != null && next.error != prev?.error) {
        _showError(next.error!);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Back button
              IconButton(
                onPressed: () => context.go(AppRoutes.onboarding),
                icon: const Icon(Icons.arrow_back_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: KibblyTheme.background,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(KibblyTheme.radiusMd),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Header
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: KibblyTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Center(
                        child: Text(
                          authState.codeSent ? '💬' : '📱',
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      authState.codeSent
                          ? AppStrings.of(context).enterTheCode
                          : AppStrings.of(context).welcomeToKibbly,
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      authState.codeSent
                          ? AppStrings.of(context).weSentCodeTo(authState.phoneNumber ?? '')
                          : AppStrings.of(context).enterPhoneNumber,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: KibblyTheme.textSecondary,
                            height: 1.4,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Phone number input OR code input
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                child: authState.codeSent
                    ? _buildCodeInput(authState)
                    : _buildPhoneInput(authState),
              ),

              const SizedBox(height: 40),

              // Terms — with tappable links
              if (!authState.codeSent)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: KibblyTheme.textLight,
                              fontSize: 12,
                            ),
                        children: [
                          TextSpan(text: AppStrings.of(context).byContPrefix),
                          TextSpan(
                            text: AppStrings.of(context).termsOfServiceLink,
                            style: const TextStyle(
                              color: KibblyTheme.primary,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => context.push(AppRoutes.termsOfService),
                          ),
                          TextSpan(text: AppStrings.of(context).andWord),
                          TextSpan(
                            text: AppStrings.of(context).privacyPolicyLink,
                            style: const TextStyle(
                              color: KibblyTheme.primary,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => context.push(AppRoutes.privacyPolicy),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneInput(PhoneAuthState authState) {
    return Column(
      key: const ValueKey('phoneInput'),
      children: [
        // Phone number field — entire row forced LTR
        Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2F8),
            borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          ),
          child: Row(
            children: [
              // Country code picker
              InkWell(
                onTap: _showCountryPicker,
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedCountryFlag,
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _selectedCountryCode,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: KibblyTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: KibblyTheme.textSecondary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: KibblyTheme.divider,
              ),
              // Phone input — always LTR (phone numbers are universal)
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextField(
                    controller: _phoneController,
                    focusNode: _phoneFocus,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                    ),
                    decoration: InputDecoration(
                      hintText: '50 123 4567',
                      hintStyle: TextStyle(
                        color: KibblyTheme.textLight,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      filled: false,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        ),

        const SizedBox(height: 24),

        // Send code button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: authState.isLoading ? null : _sendCode,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
              ),
            ),
            child: authState.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    AppStrings.of(context).sendCode,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCodeInput(PhoneAuthState authState) {
    return Column(
      key: const ValueKey('codeInput'),
      children: [
        // 6-digit code input
        TextField(
          controller: _codeController,
          focusNode: _codeFocus,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: 12,
          ),
          decoration: InputDecoration(
            hintText: '• • • • • •',
            hintStyle: TextStyle(
              color: KibblyTheme.textLight,
              fontSize: 32,
              letterSpacing: 12,
            ),
            filled: true,
            fillColor: const Color(0xFFF0F2F8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
              borderSide: const BorderSide(
                color: KibblyTheme.primary,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          onChanged: (value) {
            if (value.length == 6) {
              _verifyCode();
            }
          },
        ),

        const SizedBox(height: 24),

        // Verify button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: authState.isLoading ? null : _verifyCode,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
              ),
            ),
            child: authState.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    AppStrings.of(context).verify,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),

        const SizedBox(height: 16),

        // Resend / Change number
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () {
                ref.read(phoneAuthProvider.notifier).reset();
                _codeController.clear();
              },
              child: Text(
                AppStrings.of(context).changeNumber,
                style: TextStyle(
                  color: KibblyTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              width: 1,
              height: 16,
              color: KibblyTheme.divider,
            ),
            TextButton(
              onPressed: authState.isLoading
                  ? null
                  : () => _sendCode(),
              child: Text(
                AppStrings.of(context).resendCode,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _onAuthSuccess() async {
    // Check if user has a profile with a family
    final firestore = ref.read(firestoreServiceProvider);
    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) return;

    final profile = await firestore.getUserProfile(user.uid);

    if (!mounted) return;

    if (profile != null && profile.hasFamily) {
      context.go(AppRoutes.home);
    } else {
      // Create bare profile if needed
      if (profile == null) {
        await firestore.createUserProfile(UserProfile(
          id: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? user.phoneNumber ?? '',
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        ));
      }
      if (mounted) context.go(AppRoutes.ageGate);
    }
  }
}
