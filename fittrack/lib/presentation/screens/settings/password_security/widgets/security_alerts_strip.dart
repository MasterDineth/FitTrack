import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/security_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass/glass_pill_chip.dart';
import '../../../../widgets/glass_surface.dart';

/// Security Email Alerts strip — shows which address receives security
/// notifications. Hidden while no account email exists (release builds with
/// no data source yet).
class SecurityAlertsStrip extends ConsumerWidget {
  const SecurityAlertsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String email = ref.watch(
      securityProvider.select((s) => s.accountEmail),
    );
    if (email.isEmpty) return const SizedBox.shrink();

    final bool isDark = context.isDark;
    final Color primary = context.ftPrimary;

    return GlassSurface(
      tier: FtGlassTier.glass1,
      radius: 16,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(Icons.mark_email_read_outlined, size: 20, color: primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Security Email Alerts',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FtText.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.ftInk,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FtText.fontFamily,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: context.ftMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Chip sizes to its label; the column above stays Expanded, so a
          // long address can never push the chip past the card width.
          GlassPillChip(
            label: 'Configured',
            textColor: primary,
            borderColor: primary.withValues(alpha: 0.25),
            fillColor: primary.withValues(alpha: isDark ? 0.20 : 0.10),
          ),
        ],
      ),
    );
  }
}
