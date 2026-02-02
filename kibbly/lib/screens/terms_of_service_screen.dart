import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../utils/theme.dart';

/// Terms of Service screen with placeholder legal text.
class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.of(context).termsOfServiceTitle,
          style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800),
        ),
        backgroundColor: KibblyTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Terms of Service',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Last updated: January 2025',
              style: TextStyle(color: KibblyTheme.textSecondary, fontSize: 13),
            ),
            SizedBox(height: 24),
            _Section(
              title: '1. Acceptance of Terms',
              body:
                  'By accessing or using Kibbly ("the App"), you agree to be bound by these Terms of Service. '
                  'If you do not agree to these terms, do not use the App.\n\n'
                  'If you are under 18, your parent or legal guardian must agree to these terms on your behalf.',
            ),
            _Section(
              title: '2. Description of Service',
              body:
                  'Kibbly is a family task management app that gamifies household chores. '
                  'The App allows families to create tasks, assign points, track completion, '
                  'and redeem virtual rewards. All "points," "coins," and "rewards" within Kibbly '
                  'are virtual and have no monetary value.',
            ),
            _Section(
              title: '3. Account Registration',
              body:
                  '• You must provide a valid phone number to create an account.\n'
                  '• You are responsible for maintaining the security of your account.\n'
                  '• You must be at least 13 years old to create an account, or have parental consent.\n'
                  '• One person may not maintain more than one account.\n'
                  '• You agree to provide accurate information.',
            ),
            _Section(
              title: '4. Family Accounts & Children',
              body:
                  '• Family admins (parents/guardians) are responsible for managing family members.\n'
                  '• By adding a child under 13 to a family, you represent that you are their parent '
                  'or legal guardian and consent to their use of the App.\n'
                  '• Parents can manage, restrict, or delete their children\'s accounts at any time.',
            ),
            _Section(
              title: '5. Acceptable Use',
              body:
                  'You agree not to:\n\n'
                  '• Manipulate points, XP, or wallet balances through unauthorized means\n'
                  '• Attempt to bypass security measures or access other users\' data\n'
                  '• Upload inappropriate, harmful, or illegal content\n'
                  '• Use the App for any commercial purpose\n'
                  '• Reverse-engineer, decompile, or disassemble the App',
            ),
            _Section(
              title: '6. Virtual Currency',
              body:
                  'Points, coins, XP, and rewards in Kibbly are virtual items with no real-world '
                  'monetary value. They cannot be exchanged for cash or transferred outside the App. '
                  'We reserve the right to modify the virtual economy at any time.',
            ),
            _Section(
              title: '7. Account Termination',
              body:
                  '• You may delete your account at any time through the App settings.\n'
                  '• We may suspend or terminate accounts that violate these terms.\n'
                  '• Upon account deletion, your data will be removed per our Privacy Policy.',
            ),
            _Section(
              title: '8. Limitation of Liability',
              body:
                  'Kibbly is provided "as is" without warranties of any kind. We are not liable for '
                  'any indirect, incidental, or consequential damages arising from your use of the App.',
            ),
            _Section(
              title: '9. Changes to Terms',
              body:
                  'We may update these terms from time to time. We will notify users of significant '
                  'changes through the App. Continued use after changes constitutes acceptance.',
            ),
            _Section(
              title: '10. Contact',
              body:
                  'Questions about these terms? Contact us:\n\n'
                  'Email: legal@kibbly.app',
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              height: 1.5,
              color: KibblyTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
