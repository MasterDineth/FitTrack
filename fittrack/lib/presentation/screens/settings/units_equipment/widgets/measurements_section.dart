import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/workout_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../notifications/widgets/notification_segmented_control.dart';
import '../../widgets/ft_settings_card.dart';

/// Measurements section with Weight (`kg`/`lbs`), Distance (`km`/`mi`), and
/// Body (`cm`/`in`) frosted segmented pill controls.
class MeasurementsSection extends ConsumerWidget {
  const MeasurementsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weightUnit = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.weightUnit),
    );
    final distanceUnit = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.distanceUnit),
    );
    final bodyUnit = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.bodyUnit),
    );
    final notifier = ref.read(workoutSettingsNotifierProvider.notifier);

    final dividerColor = context.isDark
        ? Colors.white.withValues(alpha: 0.08)
        : context.ftPrimary.withValues(alpha: 0.08);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            'MEASUREMENTS',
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
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MeasurementRow(
                title: 'Weight Unit',
                subtitle: 'Used for lifts and body weight',
                selected: weightUnit,
                options: const {'kg': 'kg', 'lbs': 'lbs'},
                onSelected: notifier.setWeightUnit,
              ),
              Divider(
                height: 1,
                thickness: 1,
                indent: 14,
                endIndent: 14,
                color: dividerColor,
              ),
              _MeasurementRow(
                title: 'Distance Unit',
                subtitle: 'Used for runs and cardio',
                selected: distanceUnit,
                options: const {'km': 'km', 'mi': 'mi'},
                onSelected: notifier.setDistanceUnit,
              ),
              Divider(
                height: 1,
                thickness: 1,
                indent: 14,
                endIndent: 14,
                color: dividerColor,
              ),
              _MeasurementRow(
                title: 'Body Measurements',
                subtitle: 'Used for height and body size',
                selected: bodyUnit,
                options: const {'cm': 'cm', 'in': 'in'},
                onSelected: notifier.setBodyUnit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MeasurementRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String selected;
  final Map<String, String> options;
  final ValueChanged<String> onSelected;

  const _MeasurementRow({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 13.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: context.ftInk,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: context.ftMuted,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          NotificationSegmentedControl<String>(
            selected: selected,
            options: options,
            onSelected: onSelected,
          ),
        ],
      ),
    );
  }
}
