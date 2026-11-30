import 'package:flutter/material.dart';

import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass/glass_hairline_divider.dart';

/// Shared header used by the three cards on the Password & Security screen
/// (Change Password, Two-Factor Authentication, Linked Accounts):
/// a 36×36 rounded violet icon tile, the title lockup and the hairline
/// divider underneath — matching the Stitch section-header pattern.
///
/// The divider is inset by the parent card's horizontal padding (14dp), the
/// same alignment used by the Recent Activity Log's combined-card dividers,
/// so every divider on the screen has the same length.
class SecurityCardHeader extends StatelessWidget {
  const SecurityCardHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final primary = context.ftPrimary;
    final isDark = context.isDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(
                  FtGlassTheme.radiusIconTiles,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 19, color: primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FtText.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: context.ftInk,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FtText.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.ftMuted,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const GlassHairlineDivider(),
      ],
    );
  }
}
