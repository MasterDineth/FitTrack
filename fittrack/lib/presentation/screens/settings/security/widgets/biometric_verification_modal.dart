import 'package:flutter/material.dart';

import '../../../../theme/ft_glass.dart';
import '../../../../widgets/ft_primary_button.dart';
import '../../../../widgets/glass_surface.dart';
import '../../../../widgets/modals/modal_backdrop_helper.dart';

/// Presents the result of a biometric unlock verification test inside a
/// floating frosted glass modal.
Future<void> showBiometricVerificationModal({
  required BuildContext context,
  required bool success,
  required String message,
}) {
  return showBlurModal<void>(
    context: context,
    child: _BiometricVerificationModalContent(
      success: success,
      message: message,
    ),
  );
}

class _BiometricVerificationModalContent extends StatelessWidget {
  final bool success;
  final String message;

  const _BiometricVerificationModalContent({
    required this.success,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final statusColor = success ? FtGlassTheme.teal : FtGlassTheme.orange;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: GlassSurface(
          tier: FtGlassTier.glassFloating,
          radius: FtGlassTheme.radiusHero,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: isDark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: statusColor.withValues(alpha: isDark ? 0.34 : 0.24),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  success
                      ? Icons.verified_user_rounded
                      : Icons.info_outline_rounded,
                  size: 28,
                  color: statusColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                success
                    ? 'Biometric Unlock Verified'
                    : 'Verification Incomplete',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: context.ftInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: context.ftMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              FtPrimaryButton(
                label: 'Done',
                height: 48,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
