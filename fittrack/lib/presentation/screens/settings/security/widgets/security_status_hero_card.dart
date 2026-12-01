import 'package:flutter/material.dart';

import '../../../../../domain/entities/security_settings.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';

/// Reactive status hero card showing current App Lock & Biometric readiness.
class SecurityStatusHeroCard extends StatelessWidget {
  final SecuritySettings settings;

  const SecurityStatusHeroCard({
    super.key,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isLocked = settings.isAppLockEnabled;
    final isBioReady = isLocked && settings.isBiometricEnabled;

    final Color iconColor = isLocked ? context.ftPrimary : FtGlassTheme.orange;
    final Color iconBg = iconColor.withValues(alpha: isDark ? 0.22 : 0.14);

    final Color statusColor;
    final String statusLabel;
    if (!isLocked) {
      statusColor = FtGlassTheme.orange;
      statusLabel = 'Unlocked';
    } else if (isBioReady) {
      statusColor = FtGlassTheme.teal;
      statusLabel = 'Biometric Lock Ready';
    } else if (settings.isPasscodeFallbackEnabled) {
      statusColor = context.ftPrimary;
      statusLabel = 'Passcode Lock Ready';
    } else {
      statusColor = context.ftPrimary;
      statusLabel = 'App Lock Enabled';
    }

    return GlassSurface(
      tier: FtGlassTier.glass1,
      radius: FtGlassTheme.radiusCards,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: iconColor.withValues(alpha: isDark ? 0.28 : 0.18),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              isLocked ? Icons.shield_rounded : Icons.shield_outlined,
              size: 24,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isLocked ? 'App Protection Active' : 'App Lock Disabled',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: context.ftInk,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? context.ftPrimaryLight : statusColor,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isLocked
                      ? 'Your workout logs and body data lock when you leave the app.'
                      : 'Turn on app lock to protect your workout logs and body data.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: context.ftMuted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
