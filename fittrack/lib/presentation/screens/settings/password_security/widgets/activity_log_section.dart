import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../domain/entities/security_activity.dart';
import '../../../../providers/security_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass/glass_hairline_divider.dart';
import '../../../../widgets/glass/glass_pill_chip.dart';
import '../../../../widgets/glass_surface.dart';

/// Recent Activity Log — sign-ins, password changes, provider links and
/// two-factor events, newest first, rendered as one glass card with hairline
/// dividers (Stitch design).
class ActivityLogSection extends ConsumerWidget {
  const ActivityLogSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<SecurityActivity> activities = ref.watch(
      securityProvider.select((s) => s.activities),
    );
    final bool isDark = context.isDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header + event count chip (chip is not a flex child).
        Row(
          children: [
            Expanded(
              child: Text(
                'RECENT ACTIVITY LOG',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FtText.uppercase11.copyWith(color: context.ftMuted),
              ),
            ),
            const SizedBox(width: 8),
            GlassPillChip(
              label: activities.length == 1
                  ? '1 Event'
                  : '${activities.length} Events',
              textColor: context.ftPrimary,
              borderColor: context.ftPrimary.withValues(alpha: 0.25),
              fillColor: context.ftPrimary.withValues(
                alpha: isDark ? 0.20 : 0.10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GlassSurface(
          tier: FtGlassTier.glass1,
          radius: FtGlassTheme.radiusHero,
          child: activities.isEmpty
              ? const _EmptyActivityState()
              : Column(
                  children: [
                    for (int i = 0; i < activities.length; i++) ...[
                      // Inset by the row padding (14dp) so the divider
                      // aligns with the row content and has the same length
                      // as the card-header dividers elsewhere on the screen.
                      if (i > 0)
                        const GlassHairlineDivider(
                          margin: EdgeInsets.symmetric(horizontal: 14),
                        ),
                      _ActivityRow(activity: activities[i]),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.activity});

  final SecurityActivity activity;

  /// Accent tone per event category: violet for account security, teal for
  /// Apple/iOS devices, amber for Android devices.
  _RowTone _tone(BuildContext context) => switch (activity.kind) {
    SecurityActivityKind.deviceLogin =>
      activity.platform == 'iOS'
          ? _RowTone.teal(context)
          : _RowTone.amber(context),
    SecurityActivityKind.passwordChange ||
    SecurityActivityKind.providerLink ||
    SecurityActivityKind.twoFactor => _RowTone.violet(context),
  };

  @override
  Widget build(BuildContext context) {
    final _RowTone tone = _tone(context);
    final bool isDark = context.isDark;

    final IconData leadingIcon = switch (activity.kind) {
      SecurityActivityKind.passwordChange => Icons.key_rounded,
      SecurityActivityKind.providerLink => Icons.link_rounded,
      SecurityActivityKind.twoFactor => Icons.verified_user_rounded,
      SecurityActivityKind.deviceLogin =>
        activity.platform == 'iOS'
            ? Icons.smartphone_rounded
            : Icons.phone_android_rounded,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tone.background,
              borderRadius: BorderRadius.circular(FtGlassTheme.radiusIconTiles),
            ),
            alignment: Alignment.center,
            child: Icon(leadingIcon, size: 18, color: tone.foreground),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        activity.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FtText.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.ftInk,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      activity.timestamp,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FtText.fontFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: context.ftMuted.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
                if (activity.deviceInfo.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    activity.deviceInfo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FtText.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.ftMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    GlassPillChip(
                      label: activity.statusBadge,
                      height: 20,
                      fontSize: 10,
                      letterSpacing: 0.2,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 1,
                      ),
                      leading: Icon(
                        activity.statusBadge == 'Success'
                            ? Icons.verified_rounded
                            : Icons.check_circle_rounded,
                        size: 11,
                        color: tone.foreground,
                      ),
                      textColor: tone.foreground,
                      borderColor: tone.border,
                      fillColor: tone.background,
                    ),
                    if (activity.location.isNotEmpty)
                      Text(
                        '\u00b7 ${activity.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FtText.fontFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? context.ftMuted
                              : context.ftMuted.withValues(alpha: 0.9),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyActivityState extends StatelessWidget {
  const _EmptyActivityState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Icon(
            Icons.history_rounded,
            size: 28,
            color: context.ftMuted.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 8),
          Text(
            'No security activity yet',
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.ftInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Sign-ins, password changes and two-factor updates will appear '
            'here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: context.ftMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Resolved foreground/background/border trio for an accent tone.
class _RowTone {
  const _RowTone({
    required this.foreground,
    required this.background,
    required this.border,
  });

  final Color foreground;
  final Color background;
  final Color border;

  /// Darkens bright accents for light-mode text contrast (AGENTS.md §8).
  static Color _ink(BuildContext context, Color base) => context.isDark
      ? base
      : HSLColor.fromColor(base).withLightness(0.32).toColor();

  factory _RowTone.violet(BuildContext context) {
    final Color primary = context.ftPrimary;
    return _RowTone(
      foreground: _ink(context, primary),
      background: primary.withValues(alpha: context.isDark ? 0.20 : 0.10),
      border: primary.withValues(alpha: 0.30),
    );
  }

  factory _RowTone.teal(BuildContext context) {
    const Color base = FtGlassTheme.teal;
    return _RowTone(
      foreground: _ink(context, base),
      background: base.withValues(alpha: context.isDark ? 0.20 : 0.12),
      border: base.withValues(alpha: 0.35),
    );
  }

  factory _RowTone.amber(BuildContext context) {
    return context.isDark
        ? _RowTone(
            foreground: FtGlassTheme.amberBorder,
            background: FtGlassTheme.amberBorder.withValues(alpha: 0.15),
            border: FtGlassTheme.amberBorder.withValues(alpha: 0.40),
          )
        : const _RowTone(
            foreground: FtGlassTheme.amberText,
            background: FtGlassTheme.amberFill,
            border: FtGlassTheme.amberBorder,
          );
  }
}
