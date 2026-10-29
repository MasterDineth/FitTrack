import 'package:flutter/material.dart';

import '../../../widgets/ft_background_painter.dart';
import 'widgets/activity_log_section.dart';
import 'widgets/change_password_card.dart';
import 'widgets/linked_accounts_card.dart';
import 'widgets/password_security_header.dart';
import 'widgets/security_alerts_strip.dart';
import 'widgets/two_factor_card.dart';

/// Password & Security settings screen (Stitch: FitTrack Mobile Design
/// System — Password & Security).
///
/// Rebuilt on the frosted glass design system: `FtMeshBackground` substrate,
/// `FtDynamicHeader` (Category A — back button + dynamic-island bell), and
/// four `GlassSurface` sections:
///
/// 1. Change Password / Create Password (drives the 6-digit email code flow)
/// 2. Two-Factor Authentication (email + SMS)
/// 3. Linked Accounts (Google / Apple)
/// 4. Recent Activity Log + security email alerts strip
///
/// Data comes from [securityProvider] — an in-memory mock in task 1 of 2;
/// the Firebase backend plan lives in `docs/backend-plan/`.
class PasswordSecurityScreen extends StatelessWidget {
  const PasswordSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double bottomPadding = MediaQuery.paddingOf(context).bottom + 24.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: FtMeshBackground()),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 393),
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverSafeArea(
                    top: true,
                    bottom: false, // no floating dock on this screen
                    sliver: SliverPadding(
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: 4,
                        bottom: bottomPadding,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate.fixed([
                          const PasswordSecurityHeader(),
                          const SizedBox(height: 6),

                          // 1. Change Password / Create Password
                          const ChangePasswordCard(),
                          const SizedBox(height: 16),

                          // 2. Two-Factor Authentication
                          const TwoFactorCard(),
                          const SizedBox(height: 16),

                          // 3. Linked Accounts
                          const LinkedAccountsCard(),
                          const SizedBox(height: 18),

                          // 4. Recent Activity Log
                          const ActivityLogSection(),
                          const SizedBox(height: 12),

                          // 5. Security email alerts strip
                          const SecurityAlertsStrip(),
                        ]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
