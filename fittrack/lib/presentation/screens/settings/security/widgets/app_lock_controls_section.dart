import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../domain/entities/security_settings.dart';
import '../../../../providers/security_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../widgets/settings_group_card.dart';
import 'security_switch_tile.dart';

/// App Lock, Biometric Unlock, and Device Passcode/PIN Fallback controls.
class AppLockControlsSection extends ConsumerWidget {
  final SecuritySettings settings;

  const AppLockControlsSection({
    super.key,
    required this.settings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(securitySettingsNotifierProvider.notifier);
    final isDark = context.isDark;
    final primary = context.ftPrimary;
    final primaryLight = context.ftPrimaryLight;

    return SettingsGroupCard(
      title: 'APP LOCK & BIOMETRICS',
      children: [
        SecuritySwitchTile(
          icon: Icons.lock_rounded,
          iconColor: primary,
          iconBgColor: primary.withValues(alpha: isDark ? 0.22 : 0.14),
          title: 'Enable App Lock',
          subtitle: 'Lock FitTrack when you close or switch apps',
          value: settings.isAppLockEnabled,
          onChanged: notifier.toggleAppLock,
        ),
        SecuritySwitchTile(
          icon: Icons.fingerprint_rounded,
          iconColor: primaryLight,
          iconBgColor: primaryLight.withValues(alpha: isDark ? 0.22 : 0.16),
          title: 'Biometric Unlock',
          subtitle: 'Use Face ID, Touch ID, or fingerprint',
          value: settings.isBiometricEnabled,
          onChanged: notifier.toggleBiometric,
        ),
        SecuritySwitchTile(
          icon: Icons.pin_rounded,
          iconColor: FtGlassTheme.light,
          iconBgColor: FtGlassTheme.light.withValues(alpha: isDark ? 0.22 : 0.16),
          title: 'Device Passcode / PIN Fallback',
          subtitle: 'Use your device PIN if biometrics fail',
          value: settings.isPasscodeFallbackEnabled,
          onChanged: notifier.togglePasscodeFallback,
        ),
      ],
    );
  }
}
