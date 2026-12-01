import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/notifications_provider.dart';
import '../../providers/workout_settings_provider.dart';
import '../../theme/ft_glass.dart';
import '../ft_primary_button.dart';
import '../glass_surface.dart';
import '../../screens/dashboard/widgets/ft_pressable.dart';
import 'modal_backdrop_helper.dart';

/// Shows the simplified frosted glass Default Rest Timer editor sheet.
Future<void> showDefaultRestTimerModal(BuildContext context) async {
  await showBlurBottomSheet<void>(
    context: context,
    child: const _DefaultRestTimerSheet(),
  );
}

class _DefaultRestTimerSheet extends ConsumerStatefulWidget {
  const _DefaultRestTimerSheet();

  @override
  ConsumerState<_DefaultRestTimerSheet> createState() =>
      _DefaultRestTimerSheetState();
}

class _DefaultRestTimerSheetState
    extends ConsumerState<_DefaultRestTimerSheet> {
  late int _minutes;
  late int _seconds;

  static const List<String> _presets = [
    '00:30',
    '00:45',
    '01:00',
    '01:30',
    '02:00',
    '02:30',
    '03:00',
    '05:00',
  ];

  @override
  void initState() {
    super.initState();
    final currentState = ref.read(workoutSettingsProvider);
    _parseTimer(currentState.defaultRestTimer);
  }

  void _parseTimer(String timer) {
    final parts = timer.split(':');
    if (parts.length == 2) {
      _minutes = int.tryParse(parts[0]) ?? 1;
      _seconds = int.tryParse(parts[1]) ?? 30;
    } else {
      _minutes = 1;
      _seconds = 30;
    }
  }

  String get _formattedTime {
    final m = _minutes.toString().padLeft(2, '0');
    final s = _seconds.toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get _totalSeconds => (_minutes * 60) + _seconds;

  void _setTotalSeconds(int totalSecs) {
    final clamped = totalSecs.clamp(5, 900);
    setState(() {
      _minutes = clamped ~/ 60;
      _seconds = clamped % 60;
    });
  }

  void _adjustMinutes(int delta) {
    HapticFeedback.selectionClick();
    _setTotalSeconds(_totalSeconds + (delta * 60));
  }

  void _adjustSeconds(int delta) {
    HapticFeedback.selectionClick();
    _setTotalSeconds(_totalSeconds + delta);
  }

  void _selectPreset(String preset) {
    HapticFeedback.selectionClick();
    _parseTimer(preset);
    setState(() {});
  }

  void _resetToDefault() {
    HapticFeedback.selectionClick();
    setState(() {
      _minutes = 1;
      _seconds = 30;
    });
  }

  Future<void> _handleSave() async {
    final formatted = _formattedTime;
    await ref
        .read(workoutSettingsProvider.notifier)
        .setDefaultRestTimer(formatted);
    if (!mounted) return;
    Navigator.of(context).pop();
    try {
      ref.read(notificationIslandProvider.notifier).show(
            FtNotificationItem(
              id: 'rest-timer-${DateTime.now().millisecondsSinceEpoch}',
              type: FtNotificationType.system,
              title: 'Rest timer updated',
              body: 'Default rest set to $formatted',
              timestamp: DateTime.now(),
            ),
          );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final primary = context.ftPrimary;
    final ink = context.ftInk;
    final muted = context.ftMuted;
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : primary.withValues(alpha: 0.10);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: screenHeight * 0.86,
        ),
        child: GlassSurface(
          tier: FtGlassTier.glassFloating,
          radius: 28,
          backdrop: GlassBackdrop.live,
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: muted.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Default Rest Timer',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Set your default rest time between sets',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          button: true,
                          label: 'Close',
                          child: FtPressable(
                            onTap: () => Navigator.of(context).pop(),
                            pressedScale: 0.92,
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Center(
                                child: GlassSurface(
                                  tier: FtGlassTier.glass2,
                                  radius: 18,
                                  width: 36,
                                  height: 36,
                                  shadow: false,
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),

              // Body
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Digital Timer Card
                      GlassSurface(
                        tier: FtGlassTier.glass2,
                        radius: FtGlassTheme.radiusCards,
                        shadow: false,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                const SizedBox(width: 40),
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      _formattedTime,
                                      style: TextStyle(
                                        fontSize: 42,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1.0,
                                        color: ink,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Tooltip(
                                  message: 'Reset to 01:30',
                                  child: FtPressable(
                                    onTap: _resetToDefault,
                                    pressedScale: 0.92,
                                    child: SizedBox(
                                      width: 40,
                                      height: 40,
                                      child: GlassSurface(
                                        tier: FtGlassTier.glass2,
                                        radius: 12,
                                        shadow: false,
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.rotate_left_rounded,
                                          size: 18,
                                          color: muted,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _StepperBox(
                                    label: 'MIN',
                                    onMinus: () => _adjustMinutes(-1),
                                    onPlus: () => _adjustMinutes(1),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _StepperBox(
                                    label: 'SEC',
                                    onMinus: () => _adjustSeconds(-5),
                                    onPlus: () => _adjustSeconds(5),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                for (final delta in [-30, -15, 15, 30]) ...[
                                  if (delta != -30) const SizedBox(width: 6),
                                  Expanded(
                                    child: _NudgeChip(
                                      label: delta > 0
                                          ? '+${delta}s'
                                          : '${delta}s',
                                      isPositive: delta > 0,
                                      onTap: () => _adjustSeconds(delta),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quick Presets
                      Padding(
                        padding: const EdgeInsets.only(left: 2, bottom: 8),
                        child: Text(
                          'QUICK PRESETS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.55,
                            color: muted,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (int i = 0; i < 4; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            Expanded(
                              child: _PresetChip(
                                label: _presets[i],
                                isSelected: _presets[i] == _formattedTime,
                                onTap: () => _selectPreset(_presets[i]),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (int i = 4; i < 8; i++) ...[
                            if (i > 4) const SizedBox(width: 6),
                            Expanded(
                              child: _PresetChip(
                                label: _presets[i],
                                isSelected: _presets[i] == _formattedTime,
                                onTap: () => _selectPreset(_presets[i]),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Footer
              Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.paddingOf(context).bottom + 12,
                ),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: dividerColor)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FtPrimaryButton(
                      label: 'Save Rest Timer ($_formattedTime)',
                      height: 48,
                      onPressed: _handleSave,
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperBox extends StatelessWidget {
  final String label;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _StepperBox({
    required this.label,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final bg = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.55);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.80);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(FtGlassTheme.radiusTiles),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          _CircleStepButton(icon: Icons.remove_rounded, onTap: onMinus),
          Expanded(
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: context.ftMuted,
                ),
              ),
            ),
          ),
          _CircleStepButton(icon: Icons.add_rounded, onTap: onPlus),
        ],
      ),
    );
  }
}

class _CircleStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleStepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FtPressable(
      onTap: onTap,
      pressedScale: 0.92,
      child: GlassSurface(
        tier: FtGlassTier.glass2,
        radius: 10,
        width: 34,
        height: 34,
        shadow: false,
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: context.ftInk),
      ),
    );
  }
}

class _NudgeChip extends StatelessWidget {
  final String label;
  final bool isPositive;
  final VoidCallback onTap;

  const _NudgeChip({
    required this.label,
    required this.isPositive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final primary = context.ftPrimary;
    final activeColor = isDark ? context.ftPrimaryLight : primary;

    return FtPressable(
      onTap: onTap,
      pressedScale: 0.95,
      child: GlassSurface(
        tier: FtGlassTier.glass2,
        radius: 10,
        shadow: false,
        borderTint: isPositive ? primary.withValues(alpha: 0.35) : null,
        padding: const EdgeInsets.symmetric(vertical: 7),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: isPositive ? activeColor : context.ftMuted,
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final primary = context.ftPrimary;

    return FtPressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: GlassSurface(
          tier: FtGlassTier.glass2,
          radius: FtGlassTheme.radiusTiles,
          shadow: false,
          borderTint: isSelected ? primary : null,
          padding: const EdgeInsets.all(1),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(FtGlassTheme.radiusTiles - 1),
              color: isSelected
                  ? primary.withValues(alpha: isDark ? 0.28 : 0.14)
                  : Colors.transparent,
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? (isDark ? context.ftPrimaryLight : primary)
                      : context.ftInk,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
