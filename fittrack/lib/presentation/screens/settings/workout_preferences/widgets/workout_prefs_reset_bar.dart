import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/workout_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';
import '../../../../widgets/modals/modal_backdrop_helper.dart';
import '../../../dashboard/widgets/ft_pressable.dart';

/// Secondary frosted glass action bar to reset workout preferences to defaults.
class WorkoutPrefsResetBar extends ConsumerWidget {
  const WorkoutPrefsResetBar({super.key});

  Future<void> _handleResetTap(BuildContext context, WidgetRef ref) async {
    final confirmed = await showBlurModal<bool>(
      context: context,
      child: const _ConfirmResetPrefsModal(),
    );

    if (confirmed != true) return;

    HapticFeedback.mediumImpact();
    await ref.read(workoutSettingsNotifierProvider.notifier).resetToDefaults();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: context.ftPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FtGlassTheme.radiusTiles),
        ),
        content: const Text(
          'Workout preferences reset to defaults',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: 'Reset to Default Preferences',
      child: FtPressable(
        onTap: () => _handleResetTap(context, ref),
        pressedScale: 0.98,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: GlassSurface(
            tier: FtGlassTier.glass2,
            radius: FtGlassTheme.radiusPill,
            shadow: false,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                Icon(
                  Icons.restart_alt_rounded,
                  size: 18,
                  color: context.ftInk,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Reset to Default Preferences',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: context.ftInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfirmResetPrefsModal extends StatelessWidget {
  const _ConfirmResetPrefsModal();

  @override
  Widget build(BuildContext context) {
    final primary = context.ftPrimary;
    final ink = context.ftInk;
    final muted = context.ftMuted;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GlassSurface(
        tier: FtGlassTier.glassFloating,
        radius: 28,
        backdrop: GlassBackdrop.live,
        width: 340,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.restart_alt_rounded,
                size: 28,
                color: primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Reset workout preferences?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Restore the default 01:30 rest timer, tracking toggles, and audio & haptic settings.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: FtPressable(
                    onTap: () => Navigator.of(context).pop(false),
                    pressedScale: 0.96,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: GlassSurface(
                        tier: FtGlassTier.glass2,
                        radius: 18,
                        shadow: false,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'Cancel',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FtPressable(
                    onTap: () => Navigator.of(context).pop(true),
                    pressedScale: 0.96,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.30),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'Reset',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
