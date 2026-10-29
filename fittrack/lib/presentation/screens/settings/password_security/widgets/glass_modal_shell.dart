import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';

/// Shared frosted container for every centered modal on the Password &
/// Security screen (verification code, two-factor setup, unlink confirm).
///
/// Uses `GlassSurface(glassFloating)` over a **live** backdrop so the sheet
/// stays blurred over scrolling content and obeys the Appearance screen's
/// transparency/blur controls. `showBlurModal` supplies the scrim, entrance
/// animation and close-on-barrier behaviour.
class GlassModalShell extends StatelessWidget {
  const GlassModalShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxWidth = min(355.0, MediaQuery.sizeOf(context).width - 32.0);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: GlassSurface(
        tier: FtGlassTier.glassFloating,
        backdrop: GlassBackdrop.live,
        radius: 30,
        padding: const EdgeInsets.fromLTRB(20, 44, 20, 20),
        child: child,
      ),
    );
  }
}

/// 56×56 violet gradient icon badge used at the top of the modals.
class ModalIconBadge extends StatelessWidget {
  const ModalIconBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.ftPrimary, context.ftPrimaryLight],
        ),
        boxShadow: [
          BoxShadow(
            color: context.ftPrimary.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 28, color: Colors.white),
    );
  }
}
