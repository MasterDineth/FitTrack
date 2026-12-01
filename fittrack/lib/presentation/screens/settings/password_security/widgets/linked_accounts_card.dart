import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/notifications_provider.dart';
import '../../../../providers/security_provider.dart';
import '../../../../theme/ft_glass.dart';
import '../../../../widgets/ft_primary_button.dart';
import '../../../../widgets/glass/glass_pill_chip.dart';
import '../../../../widgets/glass_surface.dart';
import '../../../../widgets/modals/modal_backdrop_helper.dart';
import 'glass_modal_shell.dart';
import 'security_card_header.dart';

/// Linked Accounts card — connect/unlink Google and Apple sign-in.
///
/// Unlinking is confirmed first and guarded so the account always keeps at
/// least one way to sign in (password or provider).
class LinkedAccountsCard extends ConsumerWidget {
  const LinkedAccountsCard({super.key});

  void _showSnack(BuildContext context, String message) {
    showInAppIslandToast(
      context,
      title: 'Linked accounts',
      body: message,
    );
  }

  Future<void> _connect(
    BuildContext context,
    WidgetRef ref,
    LinkedProvider provider,
  ) async {
    await ref.read(securityProvider.notifier).connectProvider(provider);
    if (!context.mounted) return;
    _showSnack(context, '${provider.label} account linked.');
  }

  Future<void> _unlink(
    BuildContext context,
    WidgetRef ref,
    LinkedProvider provider,
  ) async {
    final SecurityState state = ref.read(securityProvider);
    if (!state.canUnlinkProvider) {
      // Honest guard: never leave the account without a sign-in method.
      _showSnack(
        context,
        'Set a password or link another account before unlinking '
        '${provider.label}.',
      );
      return;
    }

    final bool? confirmed = await showBlurModal<bool>(
      context: context,
      child: _UnlinkSheet(provider: provider),
    );
    if (confirmed != true || !context.mounted) return;

    await ref.read(securityProvider.notifier).disconnectProvider(provider);
    if (!context.mounted) return;
    _showSnack(context, '${provider.label} account unlinked.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SecurityState state = ref.watch(securityProvider);

    return GlassSurface(
      tier: FtGlassTier.glass1,
      radius: FtGlassTheme.radiusHero,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SecurityCardHeader(
            icon: Icons.link_rounded,
            title: 'Linked Accounts',
            subtitle: 'Quick sign-in with verified third-party providers',
          ),
          const SizedBox(height: 12),
          _ProviderRow(
            provider: LinkedProvider.google,
            isLinked: state.googleLinked,
            linkedSubtitle: state.accountEmail,
            onTap: () => state.googleLinked
                ? _unlink(context, ref, LinkedProvider.google)
                : _connect(context, ref, LinkedProvider.google),
          ),
          const SizedBox(height: 10),
          _ProviderRow(
            provider: LinkedProvider.apple,
            isLinked: state.appleLinked,
            linkedSubtitle: state.accountEmail,
            onTap: () => state.appleLinked
                ? _unlink(context, ref, LinkedProvider.apple)
                : _connect(context, ref, LinkedProvider.apple),
          ),
        ],
      ),
    );
  }
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({
    required this.provider,
    required this.isLinked,
    required this.linkedSubtitle,
    required this.onTap,
  });

  final LinkedProvider provider;
  final bool isLinked;
  final String linkedSubtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;
    final bool isGoogle = provider == LinkedProvider.google;

    final Widget logo = isGoogle
        ? Icon(Icons.g_mobiledata_rounded, size: 24, color: FtGlassTheme.rose)
        : const Icon(Icons.apple, size: 18, color: Colors.white);

    return Semantics(
      button: true,
      label:
          '${isGoogle ? 'Google account' : 'Apple ID'}, ${isLinked ? 'unlink' : 'connect'}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.95),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isGoogle
                      ? (isDark
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.95))
                      : FtGlassTheme.ink,
                  borderRadius: BorderRadius.circular(
                    FtGlassTheme.radiusIconTiles,
                  ),
                  border: isGoogle
                      ? Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.2)
                              : FtGlassTheme.outlineVariant.withValues(
                                  alpha: 0.4,
                                ),
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: logo,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isGoogle ? 'Google Account' : 'Apple ID',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FtText.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: context.ftInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isLinked
                          ? (linkedSubtitle.isEmpty
                                ? 'Connected for sign-in'
                                : linkedSubtitle)
                          : (isGoogle
                                ? 'Sign in with Google'
                                : 'Sign in with Apple'),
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
                ),
              ),
              const SizedBox(width: 8),
              // Chip sizes to its label (no fixed cap): the title column stays
              // Expanded with ellipsis, so neither side can overflow when the
              // label or the system text scale grows.
              GlassPillChip(
                label: isLinked ? 'Unlink' : 'Connect',
                textColor: isLinked
                    ? context.ftInk
                    : Theme.of(context).colorScheme.onPrimary,
                borderColor: isLinked
                    ? (isDark
                          ? Colors.white.withValues(alpha: 0.14)
                          : FtGlassTheme.outlineVariant.withValues(alpha: 0.5))
                    : context.ftPrimary,
                fillColor: isLinked
                    ? (isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white.withValues(alpha: 0.70))
                    : context.ftPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Confirmation sheet shown before unlinking a provider.
class _UnlinkSheet extends StatelessWidget {
  const _UnlinkSheet({required this.provider});

  final LinkedProvider provider;

  @override
  Widget build(BuildContext context) {
    return GlassModalShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ModalIconBadge(icon: Icons.link_off_rounded),
          const SizedBox(height: 12),
          Text(
            'Unlink ${provider.label} Account?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: context.ftInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You will no longer be able to use ${provider.label} to sign in '
            'to FitTrack.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.ftMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          FtPrimaryButton(
            label: 'Unlink ${provider.label}',
            height: 48,
            backgroundColor: FtGlassTheme.rose,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: FtText.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.ftMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
