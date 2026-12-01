import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/workout_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';
import '../../../dashboard/widgets/ft_pressable.dart';
import '../../widgets/ft_settings_card.dart';

/// Hardware Defaults section with Standard Barbell and EZ-Curl Bar
/// [GlassSurface] (`glass2`) selection chips that adapt labels between
/// metric (`kg`) and imperial (`lbs`) while persisting canonical kg values.
class HardwareDefaultsCard extends ConsumerWidget {
  const HardwareDefaultsCard({super.key});

  static const List<({double kg, double lbs})> _barbellOptions = [
    (kg: 20.0, lbs: 45.0),
    (kg: 15.0, lbs: 35.0),
    (kg: 25.0, lbs: 55.0),
    (kg: 10.0, lbs: 22.0),
  ];

  static const List<({double kg, double lbs})> _ezBarOptions = [
    (kg: 10.0, lbs: 25.0),
    (kg: 7.5, lbs: 15.0),
    (kg: 12.5, lbs: 30.0),
    (kg: 5.0, lbs: 10.0),
  ];

  String _formatWeightLabel(({double kg, double lbs}) option, bool isMetric) {
    return isMetric
        ? '${option.kg.toStringAsFixed(1)} kg'
        : '${option.lbs.toStringAsFixed(1)} lbs';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weightUnit = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.weightUnit),
    );
    final barbellWeight = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.barbellWeight),
    );
    final ezBarWeight = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.ezBarWeight),
    );
    final notifier = ref.read(workoutSettingsNotifierProvider.notifier);
    final isMetric = weightUnit.toLowerCase() != 'lbs';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            'HARDWARE DEFAULTS',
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
                'Standard Barbell Weight',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: context.ftInk,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in _barbellOptions)
                    _HardwareChip(
                      label: _formatWeightLabel(option, isMetric),
                      isSelected: (barbellWeight - option.kg).abs() < 0.01,
                      semanticPrefix: 'Standard Barbell',
                      onTap: () => notifier.setBarbellWeight(option.kg),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'EZ-Curl Bar Weight',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: context.ftInk,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in _ezBarOptions)
                    _HardwareChip(
                      label: _formatWeightLabel(option, isMetric),
                      isSelected: (ezBarWeight - option.kg).abs() < 0.01,
                      semanticPrefix: 'EZ-Curl Bar',
                      onTap: () => notifier.setEzBarWeight(option.kg),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HardwareChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final String semanticPrefix;
  final VoidCallback onTap;

  const _HardwareChip({
    required this.label,
    required this.isSelected,
    required this.semanticPrefix,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final primary = context.ftPrimary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$semanticPrefix $label',
      child: FtPressable(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        pressedScale: 0.96,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1.0,
            heightFactor: 1.0,
            child: GlassSurface(
              tier: FtGlassTier.glass2,
              radius: FtGlassTheme.radiusTiles,
              shadow: false,
              borderTint: isSelected ? primary : null,
              padding: const EdgeInsets.all(1),
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    FtGlassTheme.radiusTiles - 1,
                  ),
                  color: isSelected
                      ? primary.withValues(alpha: isDark ? 0.30 : 0.16)
                      : Colors.transparent,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? (isDark ? context.ftPrimaryLight : primary)
                        : context.ftInk,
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
