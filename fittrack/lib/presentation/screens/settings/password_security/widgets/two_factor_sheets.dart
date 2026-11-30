import 'package:flutter/material.dart';

import '../../../../theme/ft_glass.dart';
import '../../../../widgets/ft_primary_button.dart';
import 'glass_modal_shell.dart';
import 'password_field_well.dart';

/// Modal sheets for the two-factor flows: the shared confirmation sheet that
/// turns an email/SMS channel on or off, and the phone-number entry step of
/// the SMS setup flow. Both are driven by `TwoFactorCard`.

/// Shared confirmation / information sheet for a two-factor channel.
class TwoFactorSheet extends StatelessWidget {
  const TwoFactorSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.destructive,
    required this.onConfirm,
  });

  final IconData icon;
  final String title;
  final String body;
  final String primaryLabel;
  final bool destructive;
  final Future<bool> Function() onConfirm;

  @override
  Widget build(BuildContext context) {
    return GlassModalShell(
      child: _TwoFactorSheetBody(
        icon: icon,
        title: title,
        body: body,
        primaryLabel: primaryLabel,
        destructive: destructive,
        onConfirm: onConfirm,
      ),
    );
  }
}

class _TwoFactorSheetBody extends StatefulWidget {
  const _TwoFactorSheetBody({
    required this.icon,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.destructive,
    required this.onConfirm,
  });

  final IconData icon;
  final String title;
  final String body;
  final String primaryLabel;
  final bool destructive;
  final Future<bool> Function() onConfirm;

  @override
  State<_TwoFactorSheetBody> createState() => _TwoFactorSheetBodyState();
}

class _TwoFactorSheetBodyState extends State<_TwoFactorSheetBody> {
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final bool ok = await widget.onConfirm();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ModalIconBadge(icon: widget.icon),
        const SizedBox(height: 12),
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: FtText.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: context.ftInk,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.body,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: FtText.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: context.ftMuted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        FtPrimaryButton(
          label: widget.primaryLabel,
          height: 48,
          isLoading: _busy,
          backgroundColor: widget.destructive ? FtGlassTheme.rose : null,
          onPressed: _busy ? null : _confirm,
        ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(
            'Cancel',
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.ftMuted,
            ),
          ),
        ),
      ],
    );
  }
}

/// Phone-number entry step of the SMS setup flow.
class SmsPhoneSheet extends StatefulWidget {
  const SmsPhoneSheet({super.key});

  @override
  State<SmsPhoneSheet> createState() => _SmsPhoneSheetState();
}

class _SmsPhoneSheetState extends State<SmsPhoneSheet> {
  final TextEditingController _phoneController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    final String phone = _phoneController.text.trim();
    if (phone.replaceAll(RegExp(r'[^0-9]'), '').length < 7) {
      setState(() => _error = 'Enter a valid phone number.');
      return;
    }
    Navigator.of(context).pop(phone);
  }

  @override
  Widget build(BuildContext context) {
    return GlassModalShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ModalIconBadge(icon: Icons.sms_rounded),
          const SizedBox(height: 12),
          Text(
            'SMS authentication',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: context.ftInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your phone number and we\u2019ll text you a 6-digit code to '
            'verify it.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.ftMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          PasswordFieldWell(
            controller: _phoneController,
            label: 'Phone Number',
            prefixIcon: Icons.phone_rounded,
            placeholder: '+94 71 234 5678',
            obscureText: false,
            keyboardType: TextInputType.phone,
            errorText: _error,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 16),
          FtPrimaryButton(
            label: 'Send code',
            height: 48,
            trailingIcon: Icon(
              Icons.send_rounded,
              size: 18,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            onPressed: _submit,
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: FtText.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.ftMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
