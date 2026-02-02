import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';

class JoinFamilyScreen extends ConsumerStatefulWidget {
  const JoinFamilyScreen({super.key});

  @override
  ConsumerState<JoinFamilyScreen> createState() => _JoinFamilyScreenState();
}

class _JoinFamilyScreenState extends ConsumerState<JoinFamilyScreen> {
  final _codeController = TextEditingController();
  final _codeFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Reset state on entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(familySetupProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _lookupCode() {
    final code = _codeController.text.trim();
    if (code.length < 6) {
      _showError(AppStrings.of(context).enterFullCode);
      return;
    }
    ref.read(familySetupProvider.notifier).lookupFamily(code);
  }

  void _joinFamily() {
    final code = _codeController.text.trim();
    ref.read(familySetupProvider.notifier).joinFamily(code);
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

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(familySetupProvider);

    ref.listen<FamilySetupState>(familySetupProvider, (prev, next) {
      if (next.isComplete && !(prev?.isComplete ?? false)) {
        context.go(AppRoutes.home);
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),

              // Back button
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  onPressed: () => context.go(AppRoutes.createFamily),
                  icon: const Icon(Icons.arrow_back_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: KibblyTheme.background,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(KibblyTheme.radiusMd),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Header
              const Text('🔑', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 16),
              Text(
                AppStrings.of(context).joinAFamily,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.of(context).joinFamilySubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: KibblyTheme.textSecondary,
                      height: 1.4,
                    ),
              ),

              const SizedBox(height: 40),

              // Invite code input
              TextField(
                controller: _codeController,
                focusNode: _codeFocus,
                textCapitalization: TextCapitalization.characters,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 10,
                ),
                decoration: InputDecoration(
                  hintText: 'ABC123',
                  hintStyle: TextStyle(
                    color: KibblyTheme.textLight,
                    fontSize: 32,
                    letterSpacing: 10,
                    fontWeight: FontWeight.w400,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF0F2F8),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(KibblyTheme.radiusLg),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(KibblyTheme.radiusLg),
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
                  LengthLimitingTextInputFormatter(6),
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                  UpperCaseTextFormatter(),
                ],
                onChanged: (value) {
                  if (value.length == 6) {
                    _lookupCode();
                  }
                },
              ),

              const SizedBox(height: 24),

              // Family preview card (shows when code is valid)
              if (setupState.previewFamily != null) ...[
                _FamilyPreviewCard(
                  familyName: setupState.previewFamily!.name,
                  memberCount: setupState.previewFamily!.memberIds.length,
                ),
                const SizedBox(height: 24),
              ],

              // Action button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: setupState.isLoading
                      ? null
                      : setupState.previewFamily != null
                          ? _joinFamily
                          : _lookupCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: setupState.previewFamily != null
                        ? KibblyTheme.accentGreen
                        : KibblyTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(KibblyTheme.radiusFull),
                    ),
                  ),
                  child: setupState.isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          setupState.previewFamily != null
                              ? AppStrings.of(context).joinThisFamily
                              : AppStrings.of(context).lookUpCode,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 24),

              // Or create new
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppStrings.of(context).wantToStartFresh,
                    style: TextStyle(
                      color: KibblyTheme.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.createFamily),
                    child: Text(
                      AppStrings.of(context).createFamily,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Family Preview Card ────────────────────────────────────────

class _FamilyPreviewCard extends StatelessWidget {
  final String familyName;
  final int memberCount;

  const _FamilyPreviewCard({
    required this.familyName,
    required this.memberCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KibblyTheme.accentGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(
          color: KibblyTheme.accentGreen.withOpacity(0.4),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: KibblyTheme.accentGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text('🏡', style: TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      familyName,
                      style:
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${AppStrings.of(context).familyPreviewMembers(memberCount)} • ${AppStrings.of(context).readyForYou}',
                      style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: KibblyTheme.accentGreen,
                                fontWeight: FontWeight.w600,
                              ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.check_circle_rounded,
                color: KibblyTheme.accentGreen,
                size: 28,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Text Formatter ─────────────────────────────────────────────

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
