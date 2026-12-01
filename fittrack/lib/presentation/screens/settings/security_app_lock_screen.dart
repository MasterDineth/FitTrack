import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/security_settings.dart';
import '../../providers/security_settings_provider.dart';
import '../../theme/ft_glass.dart';
import '../../widgets/ambient_mesh_background.dart';
import '../../widgets/ft_primary_button.dart';
import '../../widgets/glass_surface.dart';
import 'security/widgets/app_lock_controls_section.dart';
import 'security/widgets/auto_lock_timeout_section.dart';
import 'security/widgets/privacy_safeguards_section.dart';
import 'security/widgets/security_header.dart';
import 'security/widgets/security_status_hero_card.dart';

/// Security & Privacy settings screen (`/settings/security`).
///
/// Built on FitTrack's Frosted Glass, Dynamic Theming, and Modular Header
/// systems with `securitySettingsNotifierProvider`.
class SecurityAppLockScreen extends ConsumerWidget {
  const SecurityAppLockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(securitySettingsNotifierProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverSafeArea(
                  top: true,
                  bottom: false,
                  sliver: SliverPadding(
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 4,
                      bottom: bottomInset,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate.fixed([
                        const SecurityHeader(),
                        const SizedBox(height: 6),
                        ..._buildBody(context, ref, settingsAsync),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBody(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<SecuritySettings> settingsAsync,
  ) {
    if (settingsAsync.hasError) {
      return [
        GlassSurface(
          tier: FtGlassTier.glass1,
          radius: FtGlassTheme.radiusCards,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 32,
                color: FtGlassTheme.rose,
              ),
              const SizedBox(height: 10),
              Text(
                'Unable to load security settings',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: context.ftInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Please try again to manage your app lock and privacy options.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: context.ftMuted,
                ),
              ),
              const SizedBox(height: 16),
              FtPrimaryButton(
                label: 'Try again',
                height: 46,
                onPressed: () =>
                    ref.invalidate(securitySettingsNotifierProvider),
              ),
            ],
          ),
        ),
      ];
    }

    final settings = settingsAsync.value;
    if (settings == null) {
      return [
        GlassSurface(
          tier: FtGlassTier.glass1,
          radius: FtGlassTheme.radiusCards,
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
          child: Center(
            child: CircularProgressIndicator(
              color: context.ftPrimary,
            ),
          ),
        ),
      ];
    }

    return [
      SecurityStatusHeroCard(settings: settings),
      const SizedBox(height: 20),
      AppLockControlsSection(settings: settings),
      AutoLockTimeoutSection(settings: settings),
      const SizedBox(height: 20),
      PrivacySafeguardsSection(settings: settings),
    ];
  }
}
