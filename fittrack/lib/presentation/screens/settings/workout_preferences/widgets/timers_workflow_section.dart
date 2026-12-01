import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/workout_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/modals/default_rest_timer_modal.dart';
import '../../widgets/ft_switch_row.dart';
import '../../widgets/settings_group_card.dart';
import '../../widgets/settings_tile_row.dart';

/// Timers & Workflow preferences group: Default Rest Timer, Auto-Start, and Screen Awake.
class TimersWorkflowSection extends ConsumerWidget {
  const TimersWorkflowSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final defaultRestTimer = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.defaultRestTimer),
    );
    final autoStartRestTimer = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.autoStartRestTimer),
    );
    final keepScreenAwake = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.keepScreenAwake),
    );
    final notifier = ref.read(workoutSettingsNotifierProvider.notifier);
    final primary = context.ftPrimary;

    return SettingsGroupCard(
      title: 'TIMERS & WORKFLOW',
      children: [
        SettingsTileRow(
          icon: Icons.timer_outlined,
          iconBgColor: FtGlassTheme.teal.withValues(alpha: 0.14),
          iconColor: FtGlassTheme.teal,
          title: 'Default Rest Timer',
          subtitle: 'Rest time between sets',
          trailingPreview: defaultRestTimer,
          trailingPreviewColor: primary,
          onTap: () => showDefaultRestTimerModal(context),
        ),
        FtSwitchRow(
          icon: Icons.play_arrow_rounded,
          iconBgColor: primary.withValues(alpha: 0.14),
          iconColor: primary,
          title: 'Auto-Start Rest Timer',
          subtitle: 'Start countdown after each set',
          value: autoStartRestTimer,
          onChanged: notifier.toggleAutoStartRestTimer,
        ),
        FtSwitchRow(
          icon: Icons.wb_sunny_outlined,
          iconBgColor: FtGlassTheme.orange.withValues(alpha: 0.14),
          iconColor: FtGlassTheme.orange,
          title: 'Keep Screen Awake',
          subtitle: 'Keep display on during workouts',
          value: keepScreenAwake,
          onChanged: notifier.toggleKeepScreenAwake,
        ),
      ],
    );
  }
}
