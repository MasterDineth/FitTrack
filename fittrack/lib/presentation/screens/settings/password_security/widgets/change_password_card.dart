import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/notifications_provider.dart';
import '../../../../providers/security_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/ft_primary_button.dart';
import '../../../../widgets/glass_surface.dart';
import '../password_rules.dart';
import 'password_field_well.dart';
import 'password_strength_meter.dart';
import 'password_verification_modal.dart';
import 'security_card_header.dart';

/// Change Password card (email/password accounts) and Create Password card
/// (accounts signed in with Google/Apple that have no password yet).
///
/// Form state lives in local controllers — passwords never enter the provider
/// (AGENTS.md §10). Submitting validates inline, then requests the 6-digit
/// email confirmation code before anything is changed.
class ChangePasswordCard extends ConsumerStatefulWidget {
  const ChangePasswordCard({super.key});

  @override
  ConsumerState<ChangePasswordCard> createState() => _ChangePasswordCardState();
}

class _ChangePasswordCardState extends ConsumerState<ChangePasswordCard> {
  final TextEditingController _existingController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscureExisting = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  String? _existingError;
  String? _newError;
  String? _confirmError;

  @override
  void dispose() {
    _existingController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    showInAppIslandToast(
      context,
      title: 'Password security',
      body: message,
    );
  }

  Future<void> _forgotPassword() async {
    final String email = ref.read(
      securityProvider.select((s) => s.accountEmail),
    );
    await ref.read(securityProvider.notifier).sendPasswordResetLink();
    if (!mounted) return;
    _showSnack(
      email.isEmpty
          ? 'Password reset link sent to your account email.'
          : 'Password reset link sent to $email.',
    );
  }

  void _submit() {
    final bool hasPassword = ref.read(
      securityProvider.select((s) => s.hasPassword),
    );
    final rules = PasswordRules(_newController.text);

    final String? existingError =
        hasPassword && _existingController.text.isEmpty
        ? 'Enter your current password.'
        : null;
    final String? newError = rules.isStrong
        ? null
        : 'Use 8+ characters with upper and lowercase letters, a number and a symbol.';
    final String? confirmError =
        rules.matchesConfirmation(_confirmController.text)
        ? null
        : "Passwords don't match.";

    setState(() {
      _existingError = existingError;
      _newError = newError;
      _confirmError = confirmError;
    });
    if (existingError != null || newError != null || confirmError != null) {
      return;
    }

    _requestCodeAndVerify(wasCreating: !hasPassword);
  }

  Future<void> _requestCodeAndVerify({required bool wasCreating}) async {
    final notifier = ref.read(securityProvider.notifier);
    await notifier.requestSecurityCode();
    if (!mounted) return;

    final String email = ref.read(
      securityProvider.select((s) => s.accountEmail),
    );
    final bool? verified = await showPasswordVerificationModal(
      context: context,
      title: wasCreating ? 'Create Your Password' : 'Verify Password Reset',
      target: maskEmailForDisplay(email),
      instruction: wasCreating
          ? 'Enter it below to finish creating your password.'
          : 'Enter it below to complete your password update.',
      confirmLabel: wasCreating
          ? 'Confirm & Create Password'
          : 'Confirm & Update Password',
      onVerify: (code) async {
        await notifier.completePasswordUpdate(wasCreating: wasCreating);
        return true;
      },
      onResend: notifier.requestSecurityCode,
    );
    if (!mounted || verified != true) return;

    setState(() {
      _existingController.clear();
      _newController.clear();
      _confirmController.clear();
      _existingError = null;
      _newError = null;
      _confirmError = null;
    });
    _showSnack(wasCreating ? 'Password created.' : 'Password updated.');
  }

  @override
  Widget build(BuildContext context) {
    final bool isRequestingCode = ref.watch(
      securityProvider.select((s) => s.isRequestingCode),
    );
    final bool hasPassword = ref.watch(
      securityProvider.select((s) => s.hasPassword),
    );
    final String accountEmail = ref.watch(
      securityProvider.select((s) => s.accountEmail),
    );

    final String subtitle = hasPassword
        ? 'Requires your current password'
        : accountEmail.isEmpty
        ? 'Choose a password for your account'
        : 'Choose a password for $accountEmail';

    return GlassSurface(
      tier: FtGlassTier.glass1,
      radius: FtGlassTheme.radiusHero,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SecurityCardHeader(
            icon: Icons.lock_reset_rounded,
            title: hasPassword ? 'Change Password' : 'Create Password',
            subtitle: subtitle,
          ),
          const SizedBox(height: 12),

          // Flow 2 only: the current password of an email/password account.
          if (hasPassword) ...[
            PasswordFieldWell(
              controller: _existingController,
              label: 'Existing Password',
              prefixIcon: Icons.key_rounded,
              placeholder: 'Enter current password',
              obscureText: _obscureExisting,
              errorText: _existingError,
              onChanged: (_) {
                if (_existingError != null) {
                  setState(() => _existingError = null);
                }
              },
              onToggleVisibility: () =>
                  setState(() => _obscureExisting = !_obscureExisting),
              trailing: Semantics(
                button: true,
                label: 'Forgot password, send reset link',
                child: GestureDetector(
                  onTap: _forgotPassword,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'forgot?',
                      style: TextStyle(
                        fontFamily: FtText.fontFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: context.ftPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          PasswordFieldWell(
            controller: _newController,
            label: 'New Password',
            prefixIcon: Icons.lock_rounded,
            placeholder: hasPassword
                ? 'Create new strong password'
                : 'Enter a new password',
            obscureText: _obscureNew,
            errorText: _newError,
            // Rebuilds the strength meter on every keystroke and clears
            // stale validation errors.
            onChanged: (_) => setState(() {
              _newError = null;
              _confirmError = null;
            }),
            onToggleVisibility: () =>
                setState(() => _obscureNew = !_obscureNew),
          ),
          const SizedBox(height: 10),

          PasswordStrengthMeter(value: _newController.text),
          const SizedBox(height: 12),

          PasswordFieldWell(
            controller: _confirmController,
            label: 'Confirm New Password',
            prefixIcon: Icons.task_alt_rounded,
            placeholder: 'Re-type new password',
            obscureText: _obscureConfirm,
            errorText: _confirmError,
            onChanged: (_) {
              if (_confirmError != null) {
                setState(() => _confirmError = null);
              }
            },
            onToggleVisibility: () =>
                setState(() => _obscureConfirm = !_obscureConfirm),
          ),
          const SizedBox(height: 14),

          FtPrimaryButton(
            label: hasPassword ? 'Reset Password' : 'Create Password',
            height: 48,
            isLoading: isRequestingCode,
            trailingIcon: Icon(
              Icons.lock_clock,
              size: 19,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            onPressed: _submit,
          ),
          const SizedBox(height: 8),

          // Supporting caption from the Stitch design.
          Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 296),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.mail_outline_rounded,
                    size: 13,
                    color: context.ftMuted.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Will prompt for a 6-digit email confirmation code',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FtText.fontFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: context.ftMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
