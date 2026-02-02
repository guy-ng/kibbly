import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../utils/theme.dart';

/// Privacy Policy screen with placeholder legal text.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.of(context).privacyPolicyTitle,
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
              'Privacy Policy',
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
              title: '1. Information We Collect',
              body:
                  'Kibbly collects the following information to provide our family task management service:\n\n'
                  '• Phone number (for authentication)\n'
                  '• Display name and optional profile photo\n'
                  '• Family membership and task activity data\n'
                  '• Device information for push notifications\n'
                  '• Photos uploaded as task completion proofs\n\n'
                  'We do not collect precise location data, browsing history, or data from other apps.',
            ),
            _Section(
              title: '2. Children\'s Privacy (COPPA)',
              body:
                  'Kibbly is designed for family use including children under 13. We comply with the '
                  'Children\'s Online Privacy Protection Act (COPPA):\n\n'
                  '• Children under 13 may only use Kibbly with verifiable parental consent.\n'
                  '• Parents/guardians must create the family and add children.\n'
                  '• A parent or guardian must verify they consent to their child\'s use of the app.\n'
                  '• Parents can review, modify, or delete their child\'s data at any time through the app.\n'
                  '• We do not condition a child\'s participation on providing more data than necessary.\n'
                  '• We do not share children\'s personal information with third parties.',
            ),
            _Section(
              title: '3. How We Use Your Information',
              body:
                  '• To provide and maintain the Kibbly service\n'
                  '• To manage family memberships and task tracking\n'
                  '• To send push notifications about tasks and achievements\n'
                  '• To display leaderboards and progress within your family\n'
                  '• To improve and personalize the app experience',
            ),
            _Section(
              title: '4. Data Sharing',
              body:
                  'We do not sell your personal information. Your data is shared only:\n\n'
                  '• Within your family group (other family members can see shared task data)\n'
                  '• With Firebase/Google Cloud for hosting and authentication\n'
                  '• When required by law',
            ),
            _Section(
              title: '5. Data Retention & Deletion',
              body:
                  'We retain your data for as long as your account is active. You can:\n\n'
                  '• Delete your account at any time from Settings\n'
                  '• Leave a family to remove your member data\n'
                  '• Family admins can delete the entire family and all associated data\n\n'
                  'When you delete your account, we remove your profile, member records, '
                  'and uploaded files within 30 days.',
            ),
            _Section(
              title: '6. Data Security',
              body:
                  'We use industry-standard security measures including:\n\n'
                  '• Encrypted data transmission (TLS/SSL)\n'
                  '• Firebase Authentication for secure sign-in\n'
                  '• Firestore security rules to restrict data access\n'
                  '• Server-side validation of all game economy transactions',
            ),
            _Section(
              title: '7. Your Rights (GDPR)',
              body:
                  'If you are in the European Economic Area, you have the right to:\n\n'
                  '• Access your personal data\n'
                  '• Correct inaccurate data\n'
                  '• Request deletion of your data\n'
                  '• Object to processing\n'
                  '• Data portability\n\n'
                  'To exercise these rights, use the in-app account management features or '
                  'contact us at privacy@kibbly.app.',
            ),
            _Section(
              title: '8. Contact Us',
              body:
                  'For privacy questions or concerns:\n\n'
                  'Email: privacy@kibbly.app\n'
                  'Address: [Your Company Address]',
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
