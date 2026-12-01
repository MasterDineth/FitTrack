import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import 'package:fittrack/domain/entities/security_settings.dart';
import 'package:fittrack/domain/repositories/i_security_repository.dart';
import 'package:fittrack/presentation/providers/repository_providers.dart';
import 'package:fittrack/presentation/providers/security_settings_provider.dart';
import 'package:fittrack/presentation/providers/theme_provider.dart';
import 'package:fittrack/presentation/screens/settings/notifications/widgets/ft_switch_row.dart';
import 'package:fittrack/presentation/screens/settings/security/widgets/auto_lock_timeout_section.dart';
import 'package:fittrack/presentation/screens/settings/security/widgets/security_header.dart';
import 'package:fittrack/presentation/screens/settings/security/widgets/security_switch_tile.dart';
import 'package:fittrack/presentation/screens/settings/security_app_lock_screen.dart';
import 'package:fittrack/presentation/screens/settings/widgets/ft_settings_card.dart';
import 'package:fittrack/presentation/theme/app_theme.dart';
import 'package:fittrack/presentation/widgets/ft_primary_button.dart';
import 'package:fittrack/presentation/widgets/glass_surface.dart';
import 'package:fittrack/presentation/widgets/header/header.dart';

class _InMemorySecurityRepository implements ISecurityRepository {
  SecuritySettings stored;
  Completer<SecuritySettings>? pendingLoad;

  _InMemorySecurityRepository({
    this.stored = const SecuritySettings(),
    this.pendingLoad,
  });

  @override
  Future<SecuritySettings> getSecuritySettings() async {
    if (pendingLoad != null) {
      return pendingLoad!.future;
    }
    return stored;
  }

  @override
  Future<void> saveSecuritySettings(SecuritySettings settings) async {
    stored = settings;
  }
}

class _FakeThemeNotifier extends ThemeNotifier {
  final ThemeSettings _initial;
  _FakeThemeNotifier(this._initial);

  @override
  ThemeSettings build() => _initial;
}

class _FakeSecuritySettingsNotifier extends SecuritySettingsNotifier {
  _FakeSecuritySettingsNotifier({
    this.initial = const SecuritySettings(),
    this.biometricResult = true,
    this.authMessage = 'Biometric verification succeeded.',
  });

  final SecuritySettings initial;
  final bool biometricResult;
  final String authMessage;

  @override
  Future<SecuritySettings> build() async => initial;

  @override
  String? get lastAuthMessage => authMessage;

  @override
  Future<bool> testBiometrics() async => biometricResult;
}

Future<ProviderContainer> _pumpSecurityScreen(
  WidgetTester tester, {
  Size surfaceSize = const Size(430, 1800),
  ThemeSettings themeSettings = const ThemeSettings(
    themeMode: ThemeMode.light,
    accentColorValue: 0xFF5F3BDC,
    enableGlassTransparency: true,
    blurIntensity: 16.0,
  ),
  List<Override> overrides = const <Override>[],
  bool settle = true,
}) async {
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      themeProvider.overrideWith(() => _FakeThemeNotifier(themeSettings)),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);

  final theme = themeSettings.themeMode == ThemeMode.dark
      ? buildDarkTheme(themeSettings)
      : buildLightTheme(themeSettings);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: theme,
        home: const SecurityAppLockScreen(),
      ),
    ),
  );

  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }

  return container;
}

void main() {
  group('SecurityAppLockScreen Redesign Tests', () {
    testWidgets(
      'renders Category A header, hero card, all controls, and zero shrinkWrap',
      (tester) async {
        final repo = _InMemorySecurityRepository(
          stored: const SecuritySettings(
            isAppLockEnabled: true,
            isBiometricEnabled: true,
            isPasscodeFallbackEnabled: true,
            lockTimeout: LockTimeout.immediate,
            hideContent: true,
            requireForSensitive: true,
            failedAttemptsCooldown: true,
          ),
        );

        await _pumpSecurityScreen(
          tester,
          overrides: [
            securityRepositoryProvider.overrideWithValue(repo),
          ],
        );

        // Header checks (Category A: back button + title/subtitle + bell, no avatar)
        expect(find.text('Security & Privacy'), findsOneWidget);
        expect(
          find.text('App lock, biometrics & privacy shield'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        expect(find.byType(FtNotificationBell), findsOneWidget);
        expect(find.byType(FtHeaderAvatar), findsNothing);

        final backButtonSemantics = find.descendant(
          of: find.byType(SecurityHeader),
          matching: find.bySemanticsLabel('Back'),
        );
        expect(tester.getSize(backButtonSemantics).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(backButtonSemantics).height, greaterThanOrEqualTo(48));

        // Hero status card
        expect(find.text('App Protection Active'), findsOneWidget);
        expect(find.text('Biometric Lock Ready'), findsOneWidget);

        // Sections & switches
        expect(find.text('APP LOCK & BIOMETRICS'), findsOneWidget);
        expect(find.text('Enable App Lock'), findsOneWidget);
        expect(find.text('Biometric Unlock'), findsOneWidget);
        expect(find.text('Device Passcode / PIN Fallback'), findsOneWidget);

        // Auto-lock timeout chips
        expect(find.text('AUTO-LOCK TIMEOUT'), findsOneWidget);
        expect(find.text('Lock after backgrounding'), findsOneWidget);
        expect(find.text('Immediately'), findsOneWidget);
        expect(find.text('5 min'), findsOneWidget);
        expect(find.text('15 min'), findsOneWidget);
        expect(find.text('30 min'), findsOneWidget);

        // Privacy safeguards & CTA
        expect(find.text('PRIVACY SAFEGUARDS'), findsOneWidget);
        expect(find.text('Hide Content in App Switcher'), findsOneWidget);
        expect(find.text('Biometrics for Sensitive Actions'), findsOneWidget);
        expect(find.text('Failed Attempts Cooldown'), findsOneWidget);
        expect(find.text('Test Biometric Unlock'), findsOneWidget);

        // Verify all 4 timeout chips sit on the same row and do not overlap
        final chipLabels = ['Immediately', '5 min', '15 min', '30 min'];
        final chipRects = chipLabels
            .map(
              (label) => tester.getRect(
                find.ancestor(
                  of: find.text(label),
                  matching: find.byType(GlassSurface),
                ),
              ),
            )
            .toList();
        for (int i = 0; i < chipRects.length; i++) {
          expect(
            (chipRects[i].center.dy - chipRects[0].center.dy).abs(),
            lessThan(1.0),
          );
          if (i > 0) {
            expect(chipRects[i].left, greaterThanOrEqualTo(chipRects[i - 1].right));
          }
        }
        final timeoutSectionWidth =
            tester.getSize(find.byType(AutoLockTimeoutSection)).width;
        expect(chipRects[1].width, lessThan(timeoutSectionWidth * 0.4));

        // Verify switch titles are full-width (no ellipsis truncation) and toggles sit lower
        final hideTile = find.ancestor(
          of: find.text('Hide Content in App Switcher'),
          matching: find.byType(SecuritySwitchTile),
        );
        final hideTitleWidget =
            tester.widget<Text>(find.text('Hide Content in App Switcher'));
        expect(hideTitleWidget.overflow, isNot(TextOverflow.ellipsis));
        final hideTitleRect =
            tester.getRect(find.text('Hide Content in App Switcher'));
        final hideSwitchRect = tester.getRect(
          find.descendant(of: hideTile, matching: find.byType(FtStitchSwitch)),
        );
        expect(hideSwitchRect.center.dy, greaterThan(hideTitleRect.center.dy));

        // Re-check single-row timeout chips at narrow 360dp phone width
        await _pumpSecurityScreen(
          tester,
          surfaceSize: const Size(360, 1800),
          overrides: [securityRepositoryProvider.overrideWithValue(repo)],
        );
        final narrowChipRects = chipLabels
            .map(
              (label) => tester.getRect(
                find.ancestor(
                  of: find.text(label),
                  matching: find.byType(GlassSurface),
                ),
              ),
            )
            .toList();
        for (int i = 0; i < narrowChipRects.length; i++) {
          expect(
            (narrowChipRects[i].center.dy - narrowChipRects[0].center.dy).abs(),
            lessThan(1.0),
          );
          if (i > 0) {
            expect(
              narrowChipRects[i].left,
              greaterThanOrEqualTo(narrowChipRects[i - 1].right),
            );
          }
        }

        // Verify zero shrinkWrap ListView/GridView
        expect(
          find.byWidgetPredicate(
            (w) => w is ListView && w.shrinkWrap || w is GridView && w.shrinkWrap,
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'wires switches and timeout chips to securitySettingsNotifierProvider and updates hero badge',
      (tester) async {
        final repo = _InMemorySecurityRepository(
          stored: const SecuritySettings(
            isAppLockEnabled: false,
            isBiometricEnabled: false,
            isPasscodeFallbackEnabled: true,
            lockTimeout: LockTimeout.immediate,
            hideContent: true,
            requireForSensitive: true,
            failedAttemptsCooldown: true,
          ),
        );

        final container = await _pumpSecurityScreen(
          tester,
          overrides: [
            securityRepositoryProvider.overrideWithValue(repo),
          ],
        );

        // Starts unlocked
        expect(find.text('App Lock Disabled'), findsOneWidget);
        expect(find.text('Unlocked'), findsOneWidget);

        // Toggle App Lock ON -> Passcode Lock Ready
        await tester.tap(find.text('Enable App Lock'));
        await tester.pumpAndSettle();
        expect(
          container.read(securitySettingsNotifierProvider).value?.isAppLockEnabled,
          isTrue,
        );
        expect(find.text('App Protection Active'), findsOneWidget);
        expect(find.text('Passcode Lock Ready'), findsOneWidget);

        // Toggle Biometric Unlock ON -> Biometric Lock Ready
        await tester.tap(find.text('Biometric Unlock'));
        await tester.pumpAndSettle();
        expect(
          container.read(securitySettingsNotifierProvider).value?.isBiometricEnabled,
          isTrue,
        );
        expect(find.text('Biometric Lock Ready'), findsOneWidget);

        // Toggle Passcode Fallback OFF
        await tester.tap(find.text('Device Passcode / PIN Fallback'));
        await tester.pumpAndSettle();
        expect(
          container
              .read(securitySettingsNotifierProvider)
              .value
              ?.isPasscodeFallbackEnabled,
          isFalse,
        );

        // Select 15 min timeout chip
        await tester.tap(find.text('15 min'));
        await tester.pumpAndSettle();
        expect(
          container.read(securitySettingsNotifierProvider).value?.lockTimeout,
          LockTimeout.min15,
        );

        // Toggle privacy safeguards
        await tester.tap(find.text('Hide Content in App Switcher'));
        await tester.pumpAndSettle();
        expect(
          container.read(securitySettingsNotifierProvider).value?.hideContent,
          isFalse,
        );

        await tester.tap(find.text('Biometrics for Sensitive Actions'));
        await tester.pumpAndSettle();
        expect(
          container
              .read(securitySettingsNotifierProvider)
              .value
              ?.requireForSensitive,
          isFalse,
        );

        await tester.tap(find.text('Failed Attempts Cooldown'));
        await tester.pumpAndSettle();
        expect(
          container
              .read(securitySettingsNotifierProvider)
              .value
              ?.failedAttemptsCooldown,
          isFalse,
        );

        // Verify persisted via repository
        expect(repo.stored.isAppLockEnabled, isTrue);
        expect(repo.stored.isBiometricEnabled, isTrue);
        expect(repo.stored.isPasscodeFallbackEnabled, isFalse);
        expect(repo.stored.lockTimeout, LockTimeout.min15);
        expect(repo.stored.hideContent, isFalse);
        expect(repo.stored.requireForSensitive, isFalse);
        expect(repo.stored.failedAttemptsCooldown, isFalse);
      },
    );

    testWidgets(
      'Test Biometric Unlock presents floating glass modal via modal_backdrop_helper',
      (tester) async {
        await _pumpSecurityScreen(
          tester,
          overrides: [
            securitySettingsProvider.overrideWith(
              () => _FakeSecuritySettingsNotifier(
                initial: const SecuritySettings(isAppLockEnabled: true),
                biometricResult: true,
                authMessage: 'Biometric verification succeeded.',
              ),
            ),
          ],
        );

        await tester.tap(
          find.widgetWithText(FtPrimaryButton, 'Test Biometric Unlock'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Biometric Unlock Verified'), findsOneWidget);
        expect(find.text('Biometric verification succeeded.'), findsOneWidget);

        // Modal uses GlassSurface with FtGlassTier.glassFloating & radius 26
        final floatingGlass = tester.widget<GlassSurface>(
          find.byWidgetPredicate(
            (w) =>
                w is GlassSurface &&
                w.tier == FtGlassTier.glassFloating &&
                w.radius == FtGlassTheme.radiusHero,
          ),
        );
        expect(floatingGlass.radius, 26.0);

        // Dismiss modal
        await tester.tap(find.widgetWithText(FtPrimaryButton, 'Done'));
        await tester.pumpAndSettle();
        expect(find.text('Biometric Unlock Verified'), findsNothing);
      },
    );

    testWidgets('handles loading and error states explicitly', (tester) async {
      final firstLoad = Completer<SecuritySettings>();
      final repo = _InMemorySecurityRepository(pendingLoad: firstLoad);

      await _pumpSecurityScreen(
        tester,
        overrides: [
          securityRepositoryProvider.overrideWithValue(repo),
        ],
        settle: false,
      );

      // Loading indicator initially while future is pending
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Complete with error -> error state with Try again button
      firstLoad.completeError(Exception('Failed to read security preferences'));
      await tester.pumpAndSettle();

      expect(find.text('Unable to load security settings'), findsOneWidget);
      expect(find.widgetWithText(FtPrimaryButton, 'Try again'), findsOneWidget);

      // Resolve cleanly and retry
      repo.pendingLoad = null;
      await tester.tap(find.widgetWithText(FtPrimaryButton, 'Try again'));
      await tester.pumpAndSettle();

      expect(find.text('App Lock Disabled'), findsOneWidget);
    });

    testWidgets(
      'adapts across Light, Slate Dark, Pure OLED Black, and Glass Off modes',
      (tester) async {
        final repo = _InMemorySecurityRepository(
          stored: const SecuritySettings(isAppLockEnabled: true),
        );

        // 1. Light mode with Glass ON
        await _pumpSecurityScreen(
          tester,
          themeSettings: const ThemeSettings(
            themeMode: ThemeMode.light,
            accentColorValue: 0xFF5F3BDC,
            enableGlassTransparency: true,
            blurIntensity: 16.0,
          ),
          overrides: [securityRepositoryProvider.overrideWithValue(repo)],
        );
        final lightCardContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(FtSettingsCard).first,
                matching: find.byType(Container),
              )
              .first,
        );
        final lightColor =
            (lightCardContainer.decoration as BoxDecoration).color!;
        expect(lightColor.a, lessThan(1.0));
        expect(find.byType(BackdropFilter), findsNothing);

        // 2. Slate Dark mode with custom accent
        await _pumpSecurityScreen(
          tester,
          themeSettings: const ThemeSettings(
            themeMode: ThemeMode.dark,
            useOledBlack: false,
            accentColorValue: 0xFF14B8A6,
            enableGlassTransparency: true,
            blurIntensity: 16.0,
          ),
          overrides: [securityRepositoryProvider.overrideWithValue(repo)],
        );
        final darkTitle = tester.widget<Text>(find.text('Security & Privacy'));
        expect(darkTitle.style?.color, Colors.white);
        expect(find.byType(BackdropFilter), findsNothing);

        // 3. Pure OLED Black mode
        await _pumpSecurityScreen(
          tester,
          themeSettings: const ThemeSettings(
            themeMode: ThemeMode.dark,
            useOledBlack: true,
            accentColorValue: 0xFF7C5CFA,
            enableGlassTransparency: true,
            blurIntensity: 16.0,
          ),
          overrides: [securityRepositoryProvider.overrideWithValue(repo)],
        );
        final oledContext = tester.element(find.text('Security & Privacy'));
        expect(oledContext.isOled, isTrue);
        expect(oledContext.ftInk, Colors.white);

        // 4. Glass Off mode (solid opaque cards, 0 BackdropFilter)
        await _pumpSecurityScreen(
          tester,
          themeSettings: const ThemeSettings(
            themeMode: ThemeMode.light,
            accentColorValue: 0xFF5F3BDC,
            enableGlassTransparency: false,
            blurIntensity: 16.0,
          ),
          overrides: [securityRepositoryProvider.overrideWithValue(repo)],
        );
        final glassOffContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(FtSettingsCard).first,
                matching: find.byType(Container),
              )
              .first,
        );
        final glassOffColor =
            (glassOffContainer.decoration as BoxDecoration).color!;
        expect(glassOffColor.a, equals(1.0));
        expect(find.byType(BackdropFilter), findsNothing);
      },
    );
  });
}
