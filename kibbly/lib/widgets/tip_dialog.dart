import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/theme.dart';

/// Modal dialog to send a tip to another family member.
///
/// Shows recipient avatar + name, amount input, sender balance,
/// validates min 1 pt & can't exceed wallet, and shows success message.
class TipDialog extends ConsumerStatefulWidget {
  final Member recipient;
  final Member sender;

  const TipDialog({
    super.key,
    required this.recipient,
    required this.sender,
  });

  /// Convenience launcher
  static Future<bool?> show(
    BuildContext context, {
    required Member recipient,
    required Member sender,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TipDialog(recipient: recipient, sender: sender),
    );
  }

  @override
  ConsumerState<TipDialog> createState() => _TipDialogState();
}

class _TipDialogState extends ConsumerState<TipDialog> {
  final _controller = TextEditingController();
  bool _loading = false;
  bool _success = false;
  String? _error;

  int get _amount => int.tryParse(_controller.text) ?? 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendTip() async {
    final amount = _amount;
    if (amount < 1) {
      setState(() => _error = 'Minimum tip is 1 point');
      return;
    }
    if (amount > widget.sender.walletBalance) {
      setState(() => _error = 'Not enough coins! You have ${widget.sender.walletBalance} 🪙');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final firestore = ref.read(firestoreServiceProvider);
      await firestore.sendTip(
        familyId: widget.sender.familyId,
        senderId: widget.sender.userId,
        senderName: widget.sender.displayName,
        receiverId: widget.recipient.userId,
        receiverName: widget.recipient.displayName,
        amount: amount,
      );
      setState(() {
        _loading = false;
        _success = true;
      });
      // Auto-close after showing success
      await Future.delayed(const Duration(milliseconds: 1800));
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusXl),
          boxShadow: [
            BoxShadow(
              color: KibblyTheme.primary.withOpacity(0.15),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: _success ? _buildSuccess() : _buildForm(),
      ),
    );
  }

  // ─── Success View ────────────────────────────────────────────

  Widget _buildSuccess() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎁', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            'Sent $_amount points to ${widget.recipient.displayName}!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Generosity is its own reward ✨',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: KibblyTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Form View ───────────────────────────────────────────────

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: KibblyTheme.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          const Text(
            'Send a Tip 🎁',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 20),

          // Recipient info
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: KibblyTheme.primaryLight.withOpacity(0.2),
                backgroundImage: widget.recipient.avatarUrl != null
                    ? NetworkImage(widget.recipient.avatarUrl!)
                    : null,
                child: widget.recipient.avatarUrl == null
                    ? Text(
                        widget.recipient.displayName.isNotEmpty
                            ? widget.recipient.displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: KibblyTheme.primary,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.recipient.displayName,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: KibblyTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Level ${widget.recipient.level} • ${widget.recipient.levelTitle}',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: KibblyTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Amount input
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.primary,
            ),
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: KibblyTheme.textLight.withOpacity(0.5),
              ),
              suffixText: '🪙',
              suffixStyle: const TextStyle(fontSize: 24),
              filled: true,
              fillColor: KibblyTheme.primary.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
                borderSide: const BorderSide(color: KibblyTheme.primary, width: 2),
              ),
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 8),

          // Sender balance
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: KibblyTheme.accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('💰', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  'Your balance: ${widget.sender.walletBalance} coins',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: KibblyTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Quick amount buttons
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [5, 10, 25, 50].map((amt) {
              final enabled = amt <= widget.sender.walletBalance;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: enabled
                      ? () {
                          _controller.text = '$amt';
                          setState(() => _error = null);
                        }
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: enabled
                          ? KibblyTheme.primary.withOpacity(0.08)
                          : KibblyTheme.divider.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                      border: Border.all(
                        color: enabled
                            ? KibblyTheme.primary.withOpacity(0.2)
                            : Colors.transparent,
                      ),
                    ),
                    child: Text(
                      '+$amt',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: enabled
                            ? KibblyTheme.primary
                            : KibblyTheme.textLight,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          // Error message
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: KibblyTheme.error,
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Send button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _sendTip,
              style: ElevatedButton.styleFrom(
                backgroundColor: KibblyTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                ),
                elevation: 0,
              ),
              child: _loading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'Send Tip 🎁',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
