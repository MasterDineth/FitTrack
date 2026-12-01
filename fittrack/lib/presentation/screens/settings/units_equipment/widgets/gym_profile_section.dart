import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/workout_settings_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../widgets/settings_group_card.dart';

/// Gym Equipment Profile section with 4 selectable equipment profile rows
/// inside a [SettingsGroupCard].
class GymProfileSection extends ConsumerWidget {
  const GymProfileSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedProfile = ref.watch(
      workoutSettingsNotifierProvider.select((s) => s.gymProfile),
    );
    final notifier = ref.read(workoutSettingsNotifierProvider.notifier);
    final primary = context.ftPrimary;
    final primaryLight = context.ftPrimaryLight;

    final profiles = [
      (
        value: 'Full Commercial Gym',
        subtitle: 'Barbells, cables, machines, dumbbells',
        icon: Icons.domain_rounded,
        iconColor: primary,
        iconBgColor: primary.withValues(alpha: 0.14),
      ),
      (
        value: 'Home Gym / Power Rack',
        subtitle: 'Squat rack, pull-up bar, barbell setup',
        icon: Icons.home_rounded,
        iconColor: FtGlassTheme.teal,
        iconBgColor: FtGlassTheme.teal.withValues(alpha: 0.14),
      ),
      (
        value: 'Dumbbells & Benches Only',
        subtitle: 'Adjustable bench & dumbbell pairs',
        icon: Icons.fitness_center_rounded,
        iconColor: primaryLight,
        iconBgColor: primaryLight.withValues(alpha: 0.16),
      ),
      (
        value: 'Bodyweight Only',
        subtitle: 'Calisthenics, bands, floor movements',
        icon: Icons.accessibility_new_rounded,
        iconColor: FtGlassTheme.orange,
        iconBgColor: FtGlassTheme.orange.withValues(alpha: 0.14),
      ),
    ];

    return SettingsGroupCard(
      title: 'GYM EQUIPMENT PROFILE',
      children: [
        for (final profile in profiles)
          _GymProfileRow(
            icon: profile.icon,
            iconColor: profile.iconColor,
            iconBgColor: profile.iconBgColor,
            title: profile.value,
            subtitle: profile.subtitle,
            isSelected: selectedProfile == profile.value,
            onTap: () => notifier.setGymProfile(profile.value),
          ),
      ],
    );
  }
}

class _GymProfileRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _GymProfileRow({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final primary = context.ftPrimary;
    final activeAccent = isDark ? context.ftPrimaryLight : primary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title, $subtitle',
      child: Material(
        color: isSelected
            ? primary.withValues(alpha: isDark ? 0.14 : 0.06)
            : Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          splashColor: primary.withValues(alpha: 0.12),
          highlightColor: primary.withValues(alpha: 0.06),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 13.0,
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDark
                          ? iconBgColor.withValues(alpha: 0.22)
                          : iconBgColor,
                      borderRadius: BorderRadius.circular(
                        FtGlassTheme.radiusIconTiles,
                      ),
                      border: Border.all(
                        color: isDark
                            ? iconColor.withValues(alpha: 0.26)
                            : iconColor.withValues(alpha: 0.16),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        size: 19,
                        color: iconColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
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
                  const SizedBox(width: 8),
                  if (isSelected)
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: activeAccent,
                    )
                  else
                    const SizedBox(width: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
