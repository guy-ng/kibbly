import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// Shows a parental consent dialog when adding a child under 13.
/// Returns true if consent was given, false/null otherwise.
Future<bool?> showParentalConsentDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _ParentalConsentDialog(),
  );
}

class _ParentalConsentDialog extends StatefulWidget {
  @override
  State<_ParentalConsentDialog> createState() => _ParentalConsentDialogState();
}

class _ParentalConsentDialogState extends State<_ParentalConsentDialog> {
  bool _consent1 = false;
  bool _consent2 = false;
  bool _consent3 = false;

  bool get _allConsented => _consent1 && _consent2 && _consent3;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
      ),
      title: const Text(
        '👶 Parental Consent Required',
        style: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'You are adding a child under 13 to your family. '
              'Under COPPA, we need your consent as a parent or legal guardian.',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            _ConsentItem(
              value: _consent1,
              onChanged: (v) => setState(() => _consent1 = v ?? false),
              text:
                  'I am the parent or legal guardian of this child and I consent to '
                  'their use of Kibbly.',
            ),
            _ConsentItem(
              value: _consent2,
              onChanged: (v) => setState(() => _consent2 = v ?? false),
              text:
                  'I understand that Kibbly will collect my child\'s display name, '
                  'task activity, and optional profile photo.',
            ),
            _ConsentItem(
              value: _consent3,
              onChanged: (v) => setState(() => _consent3 = v ?? false),
              text:
                  'I understand I can review, modify, or delete my child\'s data '
                  'at any time through the app settings.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _allConsented ? () => Navigator.pop(context, true) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: KibblyTheme.accentGreen,
          ),
          child: const Text('I Consent'),
        ),
      ],
    );
  }
}

class _ConsentItem extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;
  final String text;

  const _ConsentItem({
    required this.value,
    required this.onChanged,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: KibblyTheme.accentGreen,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(!value),
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
