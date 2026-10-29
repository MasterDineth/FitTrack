import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../theme/ft_glass.dart';

/// Shared building blocks for the 6-digit one-time code inputs used by the
/// password verification modal (email code) and the 2FA SMS verification
/// sheet. State (controllers, focus, expiry deadline) stays in the owning
/// modal — these widgets are pure view code.

/// Single 44×44 OTP digit box with focus-aware border.
class OtpDigitBox extends StatelessWidget {
  const OtpDigitBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;

    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        maxLength: 1,
        onChanged: onChanged,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        style: TextStyle(
          fontFamily: FtText.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: context.ftInk,
        ),
        decoration: InputDecoration(
          counterText: '',
          isDense: true,
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.75),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FtGlassTheme.radiusTiles),
            borderSide: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.14)
                  : FtGlassTheme.outlineVariant.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FtGlassTheme.radiusTiles),
            borderSide: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.14)
                  : FtGlassTheme.outlineVariant.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FtGlassTheme.radiusTiles),
            borderSide: BorderSide(color: context.ftPrimary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

/// Isolated 1-second countdown so the ticking stays scoped to this small
/// widget instead of rebuilding the whole modal (AGENTS.md §9).
class ExpiryCountdown extends StatefulWidget {
  const ExpiryCountdown({super.key, required this.expiresAt});

  /// Absolute deadline — keeps the remaining time accurate across rebuilds
  /// and app backgrounding.
  final DateTime expiresAt;

  @override
  State<ExpiryCountdown> createState() => _ExpiryCountdownState();
}

class _ExpiryCountdownState extends State<ExpiryCountdown> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int remaining = max(
      0,
      widget.expiresAt.difference(DateTime.now()).inSeconds,
    );
    if (remaining == 0) {
      return Text(
        'Code expired',
        style: TextStyle(
          fontFamily: FtText.fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: FtGlassTheme.rose,
        ),
      );
    }
    final String mm = (remaining ~/ 60).toString().padLeft(2, '0');
    final String ss = (remaining % 60).toString().padLeft(2, '0');
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontFamily: FtText.fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: context.ftMuted,
        ),
        children: [
          const TextSpan(text: 'Expires in '),
          TextSpan(
            text: '$mm:$ss',
            style: TextStyle(fontWeight: FontWeight.w700, color: context.ftInk),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
