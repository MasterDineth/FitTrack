import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../domain/entities/security_settings.dart';
import '../../../../providers/security_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';
import '../../../dashboard/widgets/ft_pressable.dart';
import '../../widgets/ft_settings_card.dart';

/// Auto-lock timeout selector with 4 single-row glass chips for [LockTimeout].
class AutoLockTimeoutSection extends ConsumerWidget {
  final SecuritySettings settings;

  const AutoLockTimeoutSection({
    super.key,
    required this.settings,
  });

  String _chipLabel(LockTimeout timeout) {
    switch (timeout) {
      case LockTimeout.immediate:
        return 'Immediately';
      case LockTimeout.min5:
        return '5 min';
      case LockTimeout.min15:
        return '15 min';
      case LockTimeout.min30:
        return '30 min';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(securitySettingsNotifierProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            'AUTO-LOCK TIMEOUT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.55,
              color: context.ftMuted,
            ),
          ),
        ),
        FtSettingsCard(
          radius: FtGlassTheme.radiusCards,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lock after backgrounding',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.ftInk,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Choose grace period between supersets',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: context.ftMuted,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (int i = 0; i < LockTimeout.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      flex: LockTimeout.values[i] == LockTimeout.immediate
                          ? 3
                          : 2,
                      child: _TimeoutChip(
                        label: _chipLabel(LockTimeout.values[i]),
                        isSelected:
                            settings.lockTimeout == LockTimeout.values[i],
                        onTap: () =>
                            notifier.setLockTimeout(LockTimeout.values[i]),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimeoutChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeoutChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final primary = context.ftPrimary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Auto-lock timeout $label',
      child: FtPressable(
        onTap: onTap,
        pressedScale: 0.96,
        child: SizedBox(
          height: 48,
          child: Center(
            child: GlassSurface(
              tier: FtGlassTier.glass2,
              radius: FtGlassTheme.radiusTiles,
              shadow: false,
              borderTint: isSelected ? primary : null,
              padding: const EdgeInsets.all(1),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    FtGlassTheme.radiusTiles - 1,
                  ),
                  color: isSelected
                      ? primary.withValues(alpha: isDark ? 0.24 : 0.14)
                      : Colors.transparent,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? (isDark ? context.ftInk : primary)
                          : context.ftInk,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
