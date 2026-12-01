import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../domain/entities/security_settings.dart';
import '../../../../providers/security_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/ft_primary_button.dart';
import '../../widgets/settings_group_card.dart';
import 'biometric_verification_modal.dart';
import 'security_switch_tile.dart';

/// Privacy Safeguards toggles and biometric verification action button.
class PrivacySafeguardsSection extends ConsumerStatefulWidget {
  final SecuritySettings settings;

  const PrivacySafeguardsSection({
    super.key,
    required this.settings,
  });

  @override
  ConsumerState<PrivacySafeguardsSection> createState() =>
      _PrivacySafeguardsSectionState();
}

class _PrivacySafeguardsSectionState
    extends ConsumerState<PrivacySafeguardsSection> {
  bool _isTestingBiometrics = false;

  Future<void> _handleTestBiometrics() async {
    if (_isTestingBiometrics) return;
    setState(() => _isTestingBiometrics = true);

    final notifier = ref.read(securitySettingsNotifierProvider.notifier);
    final success = await notifier.testBiometrics();
    final message = notifier.lastAuthMessage ??
        (success
            ? 'Biometric verification succeeded.'
            : 'Biometric unlock cancelled or unavailable on this device.');

    if (!mounted) return;
    setState(() => _isTestingBiometrics = false);

    await showBiometricVerificationModal(
      context: context,
      success: success,
      message: message,
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(securitySettingsNotifierProvider.notifier);
    final isDark = context.isDark;
    final settings = widget.settings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsGroupCard(
          title: 'PRIVACY SAFEGUARDS',
          children: [
            SecuritySwitchTile(
              icon: Icons.visibility_off_rounded,
              iconColor: FtGlassTheme.teal,
              iconBgColor: FtGlassTheme.teal.withValues(
                alpha: isDark ? 0.22 : 0.15,
              ),
              title: 'Hide Content in App Switcher',
              subtitle: 'Blur your screen in the recent apps list',
              value: settings.hideContent,
              onChanged: notifier.toggleHideContent,
            ),
            SecuritySwitchTile(
              icon: Icons.verified_user_rounded,
              iconColor: FtGlassTheme.orange,
              iconBgColor: FtGlassTheme.orange.withValues(
                alpha: isDark ? 0.22 : 0.15,
              ),
              title: 'Biometrics for Sensitive Actions',
              subtitle: 'Confirm identity before exporting or erasing data',
              value: settings.requireForSensitive,
              onChanged: notifier.toggleRequireForSensitive,
            ),
            SecuritySwitchTile(
              icon: Icons.timer_outlined,
              iconColor: FtGlassTheme.rose,
              iconBgColor: FtGlassTheme.rose.withValues(
                alpha: isDark ? 0.22 : 0.15,
              ),
              title: 'Failed Attempts Cooldown',
              subtitle: 'Wait 30 seconds after 5 failed tries',
              value: settings.failedAttemptsCooldown,
              onChanged: notifier.toggleFailedAttemptsCooldown,
            ),
          ],
        ),
        FtPrimaryButton(
          label: _isTestingBiometrics ? 'Verifying...' : 'Test Biometric Unlock',
          isLoading: _isTestingBiometrics,
          onPressed: _isTestingBiometrics ? null : _handleTestBiometrics,
        ),
      ],
    );
  }
}
