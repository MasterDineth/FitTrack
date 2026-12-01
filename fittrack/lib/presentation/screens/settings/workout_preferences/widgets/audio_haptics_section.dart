import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/workout_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../widgets/ft_switch_row.dart';
import '../../widgets/settings_group_card.dart';

/// Audio & Haptics preferences group: Timer Completion Chime and Haptic Feedback.
class AudioHapticsSection extends ConsumerWidget {
  const AudioHapticsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerCompletionChime = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.timerCompletionChime),
    );
    final hapticFeedback = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.hapticFeedback),
    );
    final notifier = ref.read(workoutSettingsNotifierProvider.notifier);
    final primary = context.ftPrimary;

    return SettingsGroupCard(
      title: 'AUDIO & HAPTICS',
      children: [
        FtSwitchRow(
          icon: Icons.volume_up_rounded,
          iconBgColor: primary.withValues(alpha: 0.14),
          iconColor: primary,
          title: 'Timer Completion Chime',
          subtitle: 'Play subtle cue when rest finishes',
          value: timerCompletionChime,
          onChanged: notifier.toggleTimerCompletionChime,
        ),
        FtSwitchRow(
          icon: Icons.vibration_rounded,
          iconBgColor: FtGlassTheme.teal.withValues(alpha: 0.14),
          iconColor: FtGlassTheme.teal,
          title: 'Haptic Feedback',
          subtitle: 'Tactile pulse on set log & new PRs',
          value: hapticFeedback,
          onChanged: notifier.toggleHapticFeedback,
        ),
      ],
    );
  }
}
