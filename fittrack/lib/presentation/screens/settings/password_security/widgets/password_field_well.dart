import 'package:flutter/material.dart';

import '../../../../theme/ft_glass.dart';
import '../../../../widgets/glass_surface.dart';

/// One labelled password input in the frosted "input well" style of the
/// Stitch design: uppercase label row (with an optional trailing action such
/// as `forgot?`), a `glass2` well that the text field fills edge to edge with
/// the leading icon and the visibility toggle rendered **inside** the field,
/// plus an inline error line.
class PasswordFieldWell extends StatelessWidget {
  const PasswordFieldWell({
    super.key,
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.placeholder = '',
    this.trailing,
    this.obscureText = true,
    this.errorText,
    this.onChanged,
    this.onToggleVisibility,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final String placeholder;

  /// Optional widget on the right of the label row (the `forgot?` link).
  final Widget? trailing;
  final bool obscureText;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  /// Present → the eye toggle renders and calls this.
  final VoidCallback? onToggleVisibility;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final muted = context.ftMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FtText.uppercase11.copyWith(color: context.ftMuted),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
        const SizedBox(height: 6),
        GlassSurface(
          tier: FtGlassTier.glass2,
          radius: 16,
          shadow: false,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: onChanged,
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.ftInk,
            ),
            decoration: InputDecoration(
              isDense: true,
              // Neutralise the theme's filled input pill: the glass well IS
              // the field, filled edge to edge, with the icons inside it.
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 14,
              ),
              prefixIcon: Icon(prefixIcon, size: 18, color: muted),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 20,
              ),
              suffixIcon: onToggleVisibility == null
                  ? null
                  : IconButton(
                      onPressed: onToggleVisibility,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      tooltip: obscureText ? 'Show password' : 'Hide password',
                      icon: Icon(
                        obscureText
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 18,
                        color: muted,
                      ),
                    ),
              hintText: placeholder,
              hintStyle: TextStyle(
                fontFamily: FtText.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: muted.withValues(alpha: 0.7),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: TextStyle(
              fontFamily: FtText.fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
