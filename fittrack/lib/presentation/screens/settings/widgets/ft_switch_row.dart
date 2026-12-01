import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/ft_glass.dart';
import '../notifications/widgets/ft_switch_row.dart';

/// Interactive toggle row inside a [SettingsGroupCard].
///
/// Mirrors [SettingsTileRow]'s 38×38 rounded icon container, padding, and
/// typography so navigation rows and switch rows align seamlessly inside
/// the same frosted glass card.
class FtSwitchRow extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final Color? iconBorderColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const FtSwitchRow({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    this.iconBorderColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onChanged!(!value);
              }
            : null,
        splashColor: context.ftPrimary.withValues(alpha: 0.12),
        highlightColor: context.ftPrimary.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
          child: Row(
            children: [
              // 38x38 Rounded icon container matching SettingsTileRow
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: context.isDark
                      ? iconBgColor.withValues(alpha: 0.18)
                      : iconBgColor,
                  borderRadius: BorderRadius.circular(FtGlassTheme.radiusIconTiles),
                  border: Border.all(
                    color: iconBorderColor ??
                        (context.isDark
                            ? iconColor.withValues(alpha: 0.25)
                            : iconColor.withValues(alpha: 0.15)),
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

              // Title and Subtitle text column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: context.ftInk,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: context.ftMuted,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              FtStitchSwitch(
                value: value,
                onChanged: onChanged,
                isLocked: !enabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
