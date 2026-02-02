import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';

class InviteMembersScreen extends ConsumerStatefulWidget {
  const InviteMembersScreen({super.key});

  @override
  ConsumerState<InviteMembersScreen> createState() =>
      _InviteMembersScreenState();
}

class _InviteMembersScreenState extends ConsumerState<InviteMembersScreen> {
  final _phoneController = TextEditingController();
  final List<String> _invitedNumbers = [];
  bool _codeCopied = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _addPhoneNumber() {
    final s = AppStrings.of(context);
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;
    if (phone.length < 7) {
      _showError(s.enterValidPhone);
      return;
    }
    if (_invitedNumbers.contains(phone)) {
      _showError(s.alreadyAdded);
      return;
    }

    setState(() {
      _invitedNumbers.add(phone);
      _phoneController.clear();
    });
  }

  void _removeNumber(String phone) {
    setState(() {
      _invitedNumbers.remove(phone);
    });
  }

  void _copyInviteCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    setState(() => _codeCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _codeCopied = false);
    });

    final s = AppStrings.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Text('✅ ', style: TextStyle(fontSize: 18)),
            Text(s.inviteCodeCopied,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        backgroundColor: KibblyTheme.accentGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        ),
      ),
    );
  }

  void _shareInvite(String code, String familyName) {
    // In a real app, use share_plus to open the share sheet
    // For now, copy to clipboard as a fallback
    final message =
        'Join "$familyName" on Kibbly! 🏠✨\n\nUse invite code: $code\n\nDownload Kibbly and enter the code to join our family squad!';
    Clipboard.setData(ClipboardData(text: message));
    final s = AppStrings.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Text('📋 ', style: TextStyle(fontSize: 18)),
            Expanded(
              child: Text(s.inviteMessageCopied,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        backgroundColor: KibblyTheme.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: KibblyTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        ),
      ),
    );
  }

  void _goToHome() {
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final setupState = ref.watch(familySetupProvider);
    final inviteCode = setupState.inviteCode ?? '------';
    final familyName = setupState.familyName ?? 'Your Family';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 24),

                    // Celebration header
                    const Text('🎊', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 12),
                    Text(
                      s.familyIsReady(familyName),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .displayMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.inviteFamilyMembers,
                      textAlign: TextAlign.center,
                      style:
                          Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: KibblyTheme.textSecondary,
                                height: 1.4,
                              ),
                    ),

                    const SizedBox(height: 32),

                    // Invite code card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            KibblyTheme.primary,
                            KibblyTheme.primaryDark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius:
                            BorderRadius.circular(KibblyTheme.radiusXl),
                        boxShadow: [
                          BoxShadow(
                            color: KibblyTheme.primary.withOpacity(0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            s.yourInviteCode,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Code display
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(
                                  KibblyTheme.radiusMd),
                            ),
                            child: Text(
                              inviteCode,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Copy & Share buttons
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _copyInviteCode(inviteCode),
                                  icon: Icon(
                                    _codeCopied
                                        ? Icons.check_rounded
                                        : Icons.copy_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                      _codeCopied ? s.copied : s.copy),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(
                                      color: Colors.white.withOpacity(0.5),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          KibblyTheme.radiusFull),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _shareInvite(inviteCode, familyName),
                                  icon: const Icon(Icons.share_rounded,
                                      size: 18),
                                  label: Text(s.share),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: KibblyTheme.primary,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          KibblyTheme.radiusFull),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Add phone numbers section
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        AppStrings.of(context).inviteByPhone,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Phone input row
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              hintText: '+972 50 123 4567',
                              hintStyle: TextStyle(
                                color: KibblyTheme.textLight,
                                fontWeight: FontWeight.w400,
                              ),
                              prefixIcon: const Icon(
                                Icons.phone_rounded,
                                color: KibblyTheme.textSecondary,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF0F2F8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                    KibblyTheme.radiusMd),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            onSubmitted: (_) => _addPhoneNumber(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 50,
                          width: 50,
                          child: ElevatedButton(
                            onPressed: _addPhoneNumber,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    KibblyTheme.radiusMd),
                              ),
                            ),
                            child: const Icon(Icons.add_rounded, size: 24),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // List of invited numbers
                    if (_invitedNumbers.isNotEmpty) ...[
                      ...List.generate(_invitedNumbers.length, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: KibblyTheme.accentBlue.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(
                                  KibblyTheme.radiusMd),
                              border: Border.all(
                                color:
                                    KibblyTheme.accentBlue.withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: KibblyTheme.accentBlue
                                        .withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.person_rounded,
                                      color: KibblyTheme.accentBlue,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _invitedNumbers[i],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        s.invitePending,
                                        style: TextStyle(
                                          color: KibblyTheme.accentBlue,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _removeNumber(_invitedNumbers[i]),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: KibblyTheme.textSecondary,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 8),

                      // Send invites button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _shareInvite(inviteCode, familyName);
                          },
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: Text(
                            s.sendInvites(_invitedNumbers.length),
                          ),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  KibblyTheme.radiusFull),
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 100), // Space for bottom buttons
                  ],
                ),
              ),
            ),

            // Bottom buttons (fixed)
            Container(
              padding: EdgeInsets.fromLTRB(
                24,
                16,
                24,
                MediaQuery.of(context).padding.bottom + 16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _goToHome,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: KibblyTheme.accentGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              KibblyTheme.radiusFull),
                        ),
                      ),
                      child: Text(
                        _invitedNumbers.isEmpty
                            ? s.doneLetGo
                            : s.allSetLetGo,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (_invitedNumbers.isEmpty) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _goToHome,
                      child: Text(
                        s.skipForNow,
                        style: TextStyle(
                          color: KibblyTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
