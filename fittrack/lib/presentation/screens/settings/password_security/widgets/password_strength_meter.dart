import 'package:flutter/material.dart';

import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';
import '../password_rules.dart';

/// Live password strength panel: label chip, 4-segment bar and the 2×2 rule
/// checklist from the Stitch design.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.value});

  /// The raw new-password string; the panel re-evaluates on every keystroke.
  final String value;

  /// Darkens a bright accent to a WCAG-safe text shade in light mode
  /// (the design uses teal-600/700 text while the token is teal-500).
  static Color _textShade(BuildContext context, Color base) {
    if (context.isDark) return base;
    return HSLColor.fromColor(base).withLightness(0.32).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final rules = PasswordRules(value);
    final isDark = context.isDark;

    final Color accent = switch (rules.score) {
      1 => FtGlassTheme.rose,
      2 => FtGlassTheme.orange,
      3 => context.ftPrimary,
      4 => FtGlassTheme.teal,
      _ => context.ftMuted,
    };
    final Color accentInk = _textShade(context, accent);
    final String label = rules.label;
    final bool neutral = value.isEmpty;

    final Color barEmpty = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : FtGlassTheme.outlineVariant.withValues(alpha: 0.55);

    return GlassSurface(
      tier: FtGlassTier.glass2,
      radius: 16,
      shadow: false,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label row
          Row(
            children: [
              Icon(Icons.speed_rounded, size: 15, color: context.ftPrimary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Password Strength:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FtText.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: context.ftInk,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: neutral
                      ? (isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : FtGlassTheme.outlineVariant.withValues(
                                alpha: 0.35,
                              ))
                      : accentInk.withValues(alpha: isDark ? 0.20 : 0.10),
                  borderRadius: BorderRadius.circular(FtGlassTheme.radiusPill),
                  border: Border.all(
                    color: neutral
                        ? FtGlassTheme.outlineVariant.withValues(alpha: 0.6)
                        : accentInk.withValues(alpha: 0.30),
                  ),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FtText.fontFamily,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: neutral ? context.ftMuted : accentInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 4-segment progress bar
          Row(
            children: [
              for (int i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < rules.score ? accent : barEmpty,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Rule checklist (2 columns)
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _RuleRow(met: rules.hasMinLength, label: '8+ characters'),
              _RuleRow(met: rules.hasNumber, label: 'At least 1 number'),
              _RuleRow(met: rules.hasUpperAndLower, label: 'Upper & lowercase'),
              _RuleRow(met: rules.hasSymbol, label: 'Special symbol (!#\$)'),
            ],
          ),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.met, required this.label});

  final bool met;
  final String label;

  @override
  Widget build(BuildContext context) {
    final Color ink = met
        ? PasswordStrengthMeter._textShade(context, FtGlassTheme.teal)
        : context.ftMuted;

    return SizedBox(
      width: 138,
      child: Row(
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 14,
            color: met ? ink : context.ftMuted.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: FtText.fontFamily,
                fontSize: 10,
                fontWeight: met ? FontWeight.w700 : FontWeight.w500,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
