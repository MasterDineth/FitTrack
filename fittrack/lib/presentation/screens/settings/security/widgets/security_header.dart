import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';
import '../../../../widgets/header/header.dart';
import '../../../dashboard/widgets/ft_pressable.dart';

/// Category A header for Security & Privacy settings.
///
/// Features a 40x40 frosted glass back button (with a 48x48 accessible touch
/// target), title/subtitle lockup, and the universal in-header Dynamic Island
/// notification bell anchored on the far right (`trailing: null`).
class SecurityHeader extends StatelessWidget {
  const SecurityHeader({super.key});

  void _handleBack(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/settings');
      }
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return FtDynamicHeader(
      padding: const EdgeInsets.only(top: 8.0, bottom: 14.0),
      trailing: null,
      leftChild: Row(
        children: [
          Semantics(
            button: true,
            label: 'Back',
            child: FtPressable(
              onTap: () => _handleBack(context),
              pressedScale: 0.92,
              child: SizedBox(
                width: FtHeaderTokens.minTouchTarget,
                height: FtHeaderTokens.minTouchTarget,
                child: Center(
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
                  'Security & Privacy',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: context.ftInk,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'App lock, biometrics & privacy shield',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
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
