import 'package:flutter/material.dart';

import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';
import '../../../../widgets/header/header.dart';
import '../../../dashboard/widgets/ft_pressable.dart';

/// Top header for the Password & Security settings screen.
///
/// Category A header (MODULAR_HEADER_AND_NOTIFICATIONS_GUIDE.md §3): back
/// button + title lockup on the left, the universal in-header dynamic island
/// notification bell anchored far right (`trailing: null` — no avatar).
class PasswordSecurityHeader extends StatelessWidget {
  const PasswordSecurityHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return FtDynamicHeader(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      leftChild: Row(
        children: [
          // 40×40 frosted back button with a ≥48×48 touch target.
          FtPressable(
            onTap: () => Navigator.of(context).maybePop(),
            pressedScale: 0.95,
            child: GlassSurface(
              tier: FtGlassTier.glass2,
              radius: 20,
              width: 40,
              height: 40,
              shadow: false,
              alignment: Alignment.center,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: context.ftInk,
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
                  'Password & Security',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FtText.fontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: context.ftInk,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Manage credentials & account safety',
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
    );
  }
}
