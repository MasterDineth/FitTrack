import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/notifications_provider.dart';
import '../../../../providers/security_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass/glass_pill_chip.dart';
import '../../../../widgets/glass_surface.dart';
import '../../../../widgets/modals/modal_backdrop_helper.dart';
import 'password_verification_modal.dart';
import 'security_card_header.dart';
import 'two_factor_sheets.dart';

/// Two-Factor Authentication card: email authentication status and the SMS
/// setup flow, both driving the mock backend until Firebase lands
/// (`docs/backend-plan/`).
class TwoFactorCard extends ConsumerWidget {
  const TwoFactorCard({super.key});

  void _showSnack(BuildContext context, String message) {
    showInAppIslandToast(
      context,
      title: 'Two-factor auth',
      body: message,
    );
  }

  /// Email 2FA: one confirmation sheet that turns the channel on or off.
  Future<void> _showEmailSheet(BuildContext context, WidgetRef ref) async {
    final bool active = ref.read(
      securityProvider.select((s) => s.emailTwoFactorActive),
    );
    final String email = ref.read(
      securityProvider.select((s) => s.accountEmail),
    );
    final notifier = ref.read(securityProvider.notifier);

    final bool? changed = await showBlurModal<bool>(
      context: context,
      child: TwoFactorSheet(
        icon: Icons.mark_email_read_rounded,
        title: 'Email authentication',
        body: email.isEmpty
            ? 'We send a 6-digit code to your account email whenever a new '
                  'device signs in.'
            : 'We send a 6-digit code to $email whenever a new device signs in.',
        primaryLabel: active
            ? 'Turn off email authentication'
            : 'Turn on email authentication',
        destructive: active,
        onConfirm: () async {
          await notifier.setTwoFactor(
            channel: TwoFactorChannel.email,
            enabled: !active,
          );
          return true;
        },
      ),
    );
    if (changed == true && context.mounted) {
      _showSnack(
        context,
        active
            ? 'Email authentication turned off.'
            : 'Email authentication turned on.',
      );
    }
  }

  /// SMS setup: enter a phone number → verify a 6-digit code (shared modal).
  Future<void> _showSmsSheet(BuildContext context, WidgetRef ref) async {
    final bool configured = ref.read(
      securityProvider.select((s) => s.smsTwoFactorActive),
    );
    final notifier = ref.read(securityProvider.notifier);

    if (configured) {
      final bool? changed = await showBlurModal<bool>(
        context: context,
        child: TwoFactorSheet(
          icon: Icons.sms_rounded,
          title: 'SMS authentication',
          body:
              'We text a 6-digit code to your phone whenever a new device '
              'signs in.',
          primaryLabel: 'Turn off SMS authentication',
          destructive: true,
          onConfirm: () async {
            await notifier.setTwoFactor(
              channel: TwoFactorChannel.sms,
              enabled: false,
            );
            return true;
          },
        ),
      );
      if (changed == true && context.mounted) {
        _showSnack(context, 'SMS authentication turned off.');
      }
      return;
    }

    final String? phone = await showBlurModal<String>(
      context: context,
      child: const SmsPhoneSheet(),
    );
    if (phone == null || !context.mounted) return;

    await notifier.requestSecurityCode();
    if (!context.mounted) return;
    final String tail = phone.length >= 4
        ? phone.substring(phone.length - 4)
        : phone;
    final bool? verified = await showPasswordVerificationModal(
      context: context,
      title: 'Verify Phone Number',
      target: 'the number ending in $tail',
      instruction: 'Enter it below to finish setting up SMS authentication.',
      confirmLabel: 'Confirm & Enable SMS',
      onVerify: (code) async {
        await notifier.setTwoFactor(
          channel: TwoFactorChannel.sms,
          enabled: true,
        );
        return true;
      },
      onResend: notifier.requestSecurityCode,
    );
    if (verified == true && context.mounted) {
      _showSnack(context, 'SMS authentication turned on.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool emailActive = ref.watch(
      securityProvider.select((s) => s.emailTwoFactorActive),
    );
    final bool smsActive = ref.watch(
      securityProvider.select((s) => s.smsTwoFactorActive),
    );
    final String email = ref.watch(
      securityProvider.select((s) => s.accountEmail),
    );

    return GlassSurface(
      tier: FtGlassTier.glass1,
      radius: FtGlassTheme.radiusHero,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SecurityCardHeader(
            icon: Icons.shield_outlined,
            title: 'Two-Factor Authentication (2FA)',
            subtitle: 'Add an extra layer of security to your athlete account',
          ),
          const SizedBox(height: 12),
          _TwoFactorRow(
            icon: Icons.mark_email_read_rounded,
            iconTint: context.ftPrimary,
            title: 'Email Authentication',
            subtitle: email.isEmpty
                ? 'Send a 6-digit one-time code to your account email'
                : 'Send 6-digit one-time code to $email',
            statusLabel: emailActive ? 'Active' : 'Enable',
            statusIsAction: !emailActive,
            onTap: () => _showEmailSheet(context, ref),
          ),
          const SizedBox(height: 10),
          _TwoFactorRow(
            icon: Icons.sms_rounded,
            iconTint: FtGlassTheme.teal,
            title: 'SMS / Text Message',
            subtitle: smsActive
                ? 'Text a 6-digit verification code to your phone'
                : 'Send instant verification codes to your phone',
            statusLabel: smsActive ? 'Active' : 'Configure',
            statusIsAction: !smsActive,
            onTap: () => _showSmsSheet(context, ref),
          ),
        ],
      ),
    );
  }
}

class _TwoFactorRow extends StatelessWidget {
  const _TwoFactorRow({
    required this.icon,
    required this.iconTint,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.statusIsAction,
    required this.onTap,
  });

  final IconData icon;
  final Color iconTint;
  final String title;
  final String subtitle;
  final String statusLabel;
  final bool statusIsAction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;

    return Semantics(
      button: true,
      label: '$title, $statusLabel',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.95),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconTint.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(
                    FtGlassTheme.radiusIconTiles,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 18, color: iconTint),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FtText.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: context.ftInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FtText.fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: context.ftMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Chip sizes to its label; the title stays Expanded with
              // ellipsis, so long labels never overflow at large text scales.
              GlassPillChip(
                label: statusLabel,
                textColor: statusIsAction
                    ? Theme.of(context).colorScheme.onPrimary
                    : context.ftInk,
                borderColor: statusIsAction
                    ? context.ftPrimary
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.14)
                          : FtGlassTheme.outlineVariant.withValues(alpha: 0.5)),
                fillColor: statusIsAction
                    ? context.ftPrimary
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white.withValues(alpha: 0.70)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
