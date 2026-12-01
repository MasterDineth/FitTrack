import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/workout_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../widgets/ft_switch_row.dart';
import '../../widgets/settings_group_card.dart';

/// Tracking & Progression preferences group: RPE Logging, Warm-up Sets, and Plate Calculator.
class TrackingProgressionSection extends ConsumerWidget {
  const TrackingProgressionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enableRPE = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.enableRPE),
    );
    final includeWarmups = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.includeWarmups),
    );
    final plateCalculator = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.plateCalculator),
    );
    final notifier = ref.read(workoutSettingsNotifierProvider.notifier);
    final primary = context.ftPrimary;

    return SettingsGroupCard(
      title: 'TRACKING & PROGRESSION',
      children: [
        FtSwitchRow(
          icon: Icons.bar_chart_rounded,
          iconBgColor: FtGlassTheme.rose.withValues(alpha: 0.14),
          iconColor: FtGlassTheme.rose,
          title: 'Enable RPE Logging',
          subtitle: 'Rate of Perceived Exertion (6.0–10.0) per set',
          value: enableRPE,
          onChanged: notifier.toggleEnableRPE,
        ),
        FtSwitchRow(
          icon: Icons.local_fire_department_outlined,
          iconBgColor: primary.withValues(alpha: 0.14),
          iconColor: primary,
          title: 'Include Warm-up Sets in Volume',
          subtitle: 'Count warm-up sets toward total tonnage',
          value: includeWarmups,
          onChanged: notifier.toggleIncludeWarmups,
        ),
        FtSwitchRow(
          icon: Icons.fitness_center_rounded,
          iconBgColor: FtGlassTheme.teal.withValues(alpha: 0.14),
          iconColor: FtGlassTheme.teal,
          title: 'Plate Calculator Helper',
          subtitle: 'Show per-side barbell loading breakdown',
          value: plateCalculator,
          onChanged: notifier.togglePlateCalculator,
        ),
      ],
    );
  }
}
