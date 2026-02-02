import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_strings.dart';
import '../routes/app_router.dart';
import '../services/cloud_functions_service.dart';
import '../utils/theme.dart';

/// Account settings — delete account, leave family, etc.
class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      appBar: AppBar(
        title: Text(
          s.accountSettingsTitle,
          style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800),
        ),
        backgroundColor: KibblyTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: KibblyTheme.primary),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Privacy & Legal
                _buildSectionHeader(s.legalSection),
                _buildActionTile(
                  icon: Icons.privacy_tip_rounded,
                  title: s.privacyPolicyTitle,
                  onTap: () => context.push(AppRoutes.privacyPolicy),
                ),
                _buildActionTile(
                  icon: Icons.description_rounded,
                  title: s.termsOfServiceTitle,
                  onTap: () => context.push(AppRoutes.termsOfService),
                ),

                const SizedBox(height: 24),

                // Danger zone
                _buildSectionHeader(s.accountActionsSection),
                _buildDangerTile(
                  icon: Icons.exit_to_app_rounded,
                  title: s.leaveFamily,
                  subtitle: s.removeSelfFromFamily,
                  onTap: _confirmLeaveFamily,
                ),
                _buildDangerTile(
                  icon: Icons.delete_forever_rounded,
                  title: s.deleteAccountLabel,
                  subtitle: s.deleteAccountDesc,
                  onTap: _confirmDeleteAccount,
                  isDestructive: true,
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: KibblyTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
      ),
      child: ListTile(
        leading: Icon(icon, color: KibblyTheme.primary),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }

  Widget _buildDangerTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isDestructive ? KibblyTheme.error.withOpacity(0.05) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        side: isDestructive
            ? BorderSide(color: KibblyTheme.error.withOpacity(0.2))
            : BorderSide.none,
      ),
      child: ListTile(
        leading: Icon(icon, color: KibblyTheme.error),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            color: isDestructive ? KibblyTheme.error : KibblyTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12,
            color: KibblyTheme.textSecondary,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  Future<void> _confirmLeaveFamily() async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        ),
        title: Text(
          s.leaveFamilyTitle,
          style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800),
        ),
        content: Text(
          s.leaveFamilyDialogBody,
          style: const TextStyle(fontFamily: 'Nunito'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.stay),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: KibblyTheme.error,
            ),
            child: Text(s.leave),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _isLoading = true);
      try {
        final cloudFunctions = ref.read(cloudFunctionsServiceProvider);
        await cloudFunctions.leaveFamily();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.of(context).youHaveLeftFamily),
              backgroundColor: KibblyTheme.accentGreen,
            ),
          );
          context.go(AppRoutes.createFamily);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.of(context).failedToLeaveFamily('$e')),
              backgroundColor: KibblyTheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        ),
        title: Text(
          s.deleteAccountTitle,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            color: KibblyTheme.error,
          ),
        ),
        content: Text(
          s.deleteAccountBody,
          style: const TextStyle(fontFamily: 'Nunito'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: KibblyTheme.error,
            ),
            child: Text(s.deleteForever),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _isLoading = true);
      try {
        final cloudFunctions = ref.read(cloudFunctionsServiceProvider);
        await cloudFunctions.deleteAccount();

        if (mounted) {
          context.go(AppRoutes.onboarding);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.of(context).failedToDeleteAccount('$e')),
              backgroundColor: KibblyTheme.error,
            ),
          );
        }
      }
    }
  }
}
