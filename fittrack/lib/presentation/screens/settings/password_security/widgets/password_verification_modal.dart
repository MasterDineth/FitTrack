import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../providers/notifications_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/ft_primary_button.dart';
import '../../../../widgets/glass/glass_hairline_divider.dart';
import '../../../../widgets/glass/glass_icon_button.dart';
import '../../../../widgets/modals/modal_backdrop_helper.dart';
import 'glass_modal_shell.dart';
import 'otp_widgets.dart';

/// Masks an email for display in the verification modal
/// (`dineth.athlete@example.com` → `din***@example.com`).
String maskEmailForDisplay(String email) {
  if (email.isEmpty || !email.contains('@')) return 'your account email';
  final int at = email.indexOf('@');
  final String local = email.substring(0, at);
  final String head = local.substring(0, min(3, local.length));
  return '$head***${email.substring(at)}';
}

/// Opens the shared 6-digit email confirmation modal.
///
/// Returns `true` once [onVerify] resolves successfully; `null`/`false` when
/// the user cancels, closes, or verification fails. The modal owns the OTP
/// entry, the expiry countdown and the resend action.
Future<bool?> showPasswordVerificationModal({
  required BuildContext context,
  required String title,
  required String target,
  required String instruction,
  required String confirmLabel,
  required Future<bool> Function(String code) onVerify,
  required Future<void> Function() onResend,
}) {
  return showBlurModal<bool>(
    context: context,
    child: _PasswordVerificationModal(
      title: title,
      target: target,
      instruction: instruction,
      confirmLabel: confirmLabel,
      onVerify: onVerify,
      onResend: onResend,
    ),
  );
}

const int _codeLifetimeSeconds = 300;

class _PasswordVerificationModal extends StatefulWidget {
  const _PasswordVerificationModal({
    required this.title,
    required this.target,
    required this.instruction,
    required this.confirmLabel,
    required this.onVerify,
    required this.onResend,
  });

  final String title;
  final String target;
  final String instruction;
  final String confirmLabel;
  final Future<bool> Function(String code) onVerify;
  final Future<void> Function() onResend;

  @override
  State<_PasswordVerificationModal> createState() =>
      _PasswordVerificationModalState();
}

class _PasswordVerificationModalState
    extends State<_PasswordVerificationModal> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  late DateTime _expiresAt;
  bool _verifying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _expiresAt = DateTime.now().add(
      const Duration(seconds: _codeLifetimeSeconds),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  bool get _isExpired => DateTime.now().isAfter(_expiresAt);

  void _clearCode() {
    for (final controller in _controllers) {
      controller.clear();
    }
  }

  void _onBoxChanged(int index, String value) {
    setState(() => _error = null);
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _confirm() async {
    final String code = _controllers.map((c) => c.text).join();
    if (code.length < 6) {
      setState(() => _error = 'Enter all 6 digits.');
      return;
    }
    if (_isExpired) {
      setState(() => _error = 'This code expired. Send a new one.');
      return;
    }

    setState(() => _verifying = true);
    bool verified = false;
    try {
      verified = await widget.onVerify(code);
    } catch (_) {
      // Never surface raw errors — friendly copy only (AGENTS.md §10).
      verified = false;
    }
    if (!mounted) return;
    if (verified) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _verifying = false;
      _error = 'That code didn\u2019t match. Try again.';
      _clearCode();
      _focusNodes[0].requestFocus();
    });
  }

  Future<void> _resend() async {
    await widget.onResend();
    if (!mounted) return;
    setState(() {
      _expiresAt = DateTime.now().add(
        const Duration(seconds: _codeLifetimeSeconds),
      );
      _error = null;
      _clearCode();
    });
    showInAppIslandToast(
      context,
      title: 'Verification code',
      body: 'A new code was sent.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;

    return GlassModalShell(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ModalIconBadge(icon: Icons.mark_email_unread_rounded),
              const SizedBox(height: 12),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: FtText.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: context.ftInk,
                ),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontFamily: FtText.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: context.ftMuted,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(
                      text: 'We sent a 6-digit authorization code to ',
                    ),
                    TextSpan(
                      text: widget.target,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: context.ftInk,
                      ),
                    ),
                    TextSpan(text: '. ${widget.instruction}'),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),

              // 6-digit OTP entry (3 – dash – 3). Boxes are flexible so the
              // row never overflows narrow viewports.
              Row(
                children: [
                  for (int i = 0; i < 6; i++) ...[
                    if (i == 3) ...[
                      const SizedBox(width: 5),
                      Text(
                        '\u2013',
                        style: TextStyle(
                          fontFamily: FtText.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.ftMuted.withValues(alpha: 0.5),
                        ),
                      ),
                      const SizedBox(width: 5),
                    ] else if (i > 0) ...[
                      const SizedBox(width: 7),
                    ],
                    Expanded(
                      child: OtpDigitBox(
                        controller: _controllers[i],
                        focusNode: _focusNodes[i],
                        enabled: !_verifying,
                        onChanged: (value) => _onBoxChanged(i, value),
                      ),
                    ),
                  ],
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: FtText.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Expiry countdown + resend. Both sides are flexible so the row
              // survives narrow widths / large text scales without overflow.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 14,
                          color: FtGlassTheme.orange,
                        ),
                        const SizedBox(width: 5),
                        Flexible(child: ExpiryCountdown(expiresAt: _expiresAt)),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Resend code',
                    child: GestureDetector(
                      onTap: _verifying ? null : _resend,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Text(
                          'Resend Code',
                          style: TextStyle(
                            fontFamily: FtText.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: context.ftPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              FtPrimaryButton(
                label: widget.confirmLabel,
                height: 48,
                isLoading: _verifying,
                trailingIcon: Icon(
                  Icons.verified_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                onPressed: _verifying ? null : _confirm,
              ),
              TextButton(
                onPressed: _verifying
                    ? null
                    : () => Navigator.of(context).pop(false),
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
              const SizedBox(height: 4),
              const GlassHairlineDivider(),
              const SizedBox(height: 10),
              // Row is mainAxisSize.max, so the caption gets the remaining
              // width and ellipsizes instead of overflowing on long strings
              // or large system text scales.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 13,
                    color: context.ftMuted.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'We ask for a code to confirm it\u2019s you',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FtText.fontFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: context.ftMuted.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Close button (≥48×48 touch target around a 36px glass circle).
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              button: true,
              label: 'Close',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _verifying
                    ? null
                    : () => Navigator.of(context).pop(false),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: GlassIconButton(
                      size: 36,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: isDark ? context.ftInk : context.ftMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
