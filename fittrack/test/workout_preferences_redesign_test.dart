import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fittrack/presentation/providers/notifications_provider.dart';
import 'package:fittrack/presentation/providers/shared_preferences_provider.dart';
import 'package:fittrack/presentation/providers/theme_provider.dart';
import 'package:fittrack/presentation/providers/workout_settings_provider.dart';
import 'package:fittrack/presentation/screens/dashboard/widgets/ft_pressable.dart';
import 'package:fittrack/presentation/screens/settings/widgets/ft_settings_card.dart';
import 'package:fittrack/presentation/screens/settings/widgets/ft_switch_row.dart';
import 'package:fittrack/presentation/screens/settings/widgets/settings_group_card.dart';
import 'package:fittrack/presentation/screens/settings/widgets/settings_tile_row.dart';
import 'package:fittrack/presentation/screens/settings/workout_preferences/widgets/workout_prefs_header.dart';
import 'package:fittrack/presentation/screens/settings/workout_preferences_screen.dart';
import 'package:fittrack/presentation/theme/app_theme.dart';
import 'package:fittrack/presentation/widgets/ambient_mesh_background.dart';
import 'package:fittrack/presentation/widgets/glass_surface.dart';
import 'package:fittrack/presentation/widgets/header/ft_dynamic_header.dart';
import 'package:fittrack/presentation/widgets/header/ft_header_avatar.dart';
import 'package:fittrack/presentation/widgets/header/ft_notification_bell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget buildTestApp({
    ProviderContainer? container,
    ThemeSettings themeSettings = const ThemeSettings(),
    double textScale = 1.0,
  }) {
    final lightTheme = buildLightTheme(themeSettings);
    final darkTheme = buildDarkTheme(themeSettings);

    final app = MaterialApp(
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeSettings.themeMode,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        );
      },
      home: const WorkoutPreferencesScreen(),
    );

    if (container != null) {
      return UncontrolledProviderScope(
        container: container,
        child: app,
      );
    }

    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: app,
    );
  }

  group('WorkoutPreferencesScreen Redesign', () {
    testWidgets(
      'renders root canvas, constrained layout, Category A header, and 48dp back hit target',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        expect(find.byType(AmbientMeshBackground), findsOneWidget);
        expect(find.byType(CustomScrollView), findsOneWidget);

        final constrained = tester.widget<ConstrainedBox>(
          find
              .descendant(
                of: find.byType(AmbientMeshBackground),
                matching: find.byType(ConstrainedBox),
              )
              .first,
        );
        expect(constrained.constraints.maxWidth, 430);

        // Header checks
        expect(find.byType(WorkoutPrefsHeader), findsOneWidget);
        expect(find.byType(FtDynamicHeader), findsOneWidget);
        expect(find.byType(FtNotificationBell), findsOneWidget);
        expect(find.byType(FtHeaderAvatar), findsNothing);
        expect(find.text('Workout Preferences'), findsOneWidget);
        expect(find.text('Rest timers, progression & haptics'), findsOneWidget);

        // Back button: 40x40 GlassSurface inside >=48x48 FtPressable
        final backPressable = find
            .descendant(
              of: find.byType(WorkoutPrefsHeader),
              matching: find.byType(FtPressable),
            )
            .first;
        final hitSize = tester.getSize(backPressable);
        expect(hitSize.width, greaterThanOrEqualTo(48.0));
        expect(hitSize.height, greaterThanOrEqualTo(48.0));

        final backGlass = tester.widget<GlassSurface>(
          find.descendant(
            of: backPressable,
            matching: find.byType(GlassSurface),
          ),
        );
        expect(backGlass.tier, FtGlassTier.glass2);
        expect(backGlass.radius, 20);
        expect(backGlass.width, 40);
        expect(backGlass.height, 40);
        expect(backGlass.shadow, isFalse);
      },
    );

    testWidgets(
      'renders all 3 grouped sections, tiles, switches, and reset button',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        expect(find.byType(SettingsGroupCard), findsNWidgets(3));
        expect(find.byType(SettingsTileRow), findsOneWidget);
        expect(find.byType(FtSwitchRow), findsNWidgets(7));

        expect(find.text('TIMERS & WORKFLOW'), findsOneWidget);
        expect(find.text('Default Rest Timer'), findsOneWidget);
        expect(find.text('01:30'), findsOneWidget);
        expect(find.text('Auto-Start Rest Timer'), findsOneWidget);
        expect(find.text('Keep Screen Awake'), findsOneWidget);

        expect(find.text('TRACKING & PROGRESSION'), findsOneWidget);
        expect(find.text('Enable RPE Logging'), findsOneWidget);
        expect(find.text('Include Warm-up Sets in Volume'), findsOneWidget);
        expect(find.text('Plate Calculator Helper'), findsOneWidget);

        expect(find.text('AUDIO & HAPTICS'), findsOneWidget);
        expect(find.text('Timer Completion Chime'), findsOneWidget);
        expect(find.text('Haptic Feedback'), findsOneWidget);

        expect(find.text('Reset to Default Preferences'), findsOneWidget);

        // Switch title spans full width without ellipsis clipping
        final warmupTitle = tester.widget<Text>(
          find.text('Include Warm-up Sets in Volume'),
        );
        expect(warmupTitle.overflow, isNot(TextOverflow.ellipsis));
      },
    );

    testWidgets(
      'toggling switches updates WorkoutSettingsNotifier and persists to SharedPreferences',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        // Initial defaults
        var state = container.read(workoutSettingsNotifierProvider);
        expect(state.autoStartRestTimer, isTrue);
        expect(state.keepScreenAwake, isTrue);
        expect(state.enableRPE, isTrue);
        expect(state.includeWarmups, isFalse);
        expect(state.plateCalculator, isTrue);
        expect(state.timerCompletionChime, isTrue);
        expect(state.hapticFeedback, isTrue);

        // Toggle Auto-Start Rest Timer off
        await tester.tap(find.text('Auto-Start Rest Timer'));
        await tester.pumpAndSettle();
        expect(
          container.read(workoutSettingsNotifierProvider).autoStartRestTimer,
          isFalse,
        );
        expect(prefs.getBool('workout_settings_autoStartRestTimer'), isFalse);

        // Toggle Include Warm-up Sets in Volume on
        await tester.tap(find.text('Include Warm-up Sets in Volume'));
        await tester.pumpAndSettle();
        expect(
          container.read(workoutSettingsNotifierProvider).includeWarmups,
          isTrue,
        );
        expect(prefs.getBool('workout_settings_includeWarmups'), isTrue);

        // Scroll down and toggle Audio & Haptics
        await tester.scrollUntilVisible(
          find.text('Haptic Feedback'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Timer Completion Chime'));
        await tester.pumpAndSettle();
        expect(
          container.read(workoutSettingsNotifierProvider).timerCompletionChime,
          isFalse,
        );
        expect(prefs.getBool('workout_settings_timerCompletionChime'), isFalse);

        await tester.tap(find.text('Haptic Feedback'));
        await tester.pumpAndSettle();
        expect(
          container.read(workoutSettingsNotifierProvider).hapticFeedback,
          isFalse,
        );
        expect(prefs.getBool('workout_settings_hapticFeedback'), isFalse);
      },
    );

    testWidgets(
      'Default Rest Timer row opens frosted glassFloating modal and saves selection',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Default Rest Timer'));
        // Use timed pumps because the modal pulses an indicator dot continuously.
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump(const Duration(milliseconds: 100));

        // Modal uses BackdropFilter (from modal_backdrop_helper + glassFloating)
        expect(find.byType(BackdropFilter), findsWidgets);
        final floatingGlass = tester.widgetList<GlassSurface>(
          find.byType(GlassSurface),
        ).where((g) => g.tier == FtGlassTier.glassFloating);
        expect(floatingGlass, isNotEmpty);

        // Select preset 02:00 and save
        await tester.scrollUntilVisible(
          find.text('02:00'),
          150,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.text('02:00'));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.text('Save Rest Timer (02:00)'));
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          container.read(workoutSettingsNotifierProvider).defaultRestTimer,
          '02:00',
        );
        expect(find.textContaining('Rest timer updated'), findsOneWidget);

        container.read(notificationIslandProvider.notifier).collapse();
        await tester.pumpAndSettle();
        expect(find.text('02:00'), findsOneWidget);
      },
    );

    testWidgets(
      'Reset to Default Preferences opens confirmation modal and resets on confirm',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        // Mutate state first
        await container
            .read(workoutSettingsNotifierProvider.notifier)
            .setDefaultRestTimer('03:00');
        await container
            .read(workoutSettingsNotifierProvider.notifier)
            .toggleEnableRPE(false);
        await container
            .read(workoutSettingsNotifierProvider.notifier)
            .toggleTimerCompletionChime(false);

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        expect(find.text('03:00'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Reset to Default Preferences'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        // Tap reset button -> confirmation modal
        await tester.tap(find.text('Reset to Default Preferences'));
        await tester.pumpAndSettle();

        expect(find.text('Reset workout preferences?'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Reset'), findsOneWidget);

        // Cancel preserves modified state
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(
          container.read(workoutSettingsNotifierProvider).defaultRestTimer,
          '03:00',
        );

        // Confirm resets to defaults
        await tester.tap(find.text('Reset to Default Preferences'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reset'));
        await tester.pump(const Duration(milliseconds: 500));

        final resetState = container.read(workoutSettingsNotifierProvider);
        expect(resetState.defaultRestTimer, '01:30');
        expect(resetState.enableRPE, isTrue);
        expect(resetState.timerCompletionChime, isTrue);
        expect(resetState.hapticFeedback, isTrue);
        expect(
          container.read(notificationIslandProvider)?.title,
          'Preferences reset',
        );

        container.read(notificationIslandProvider.notifier).collapse();
        await tester.scrollUntilVisible(
          find.text('Default Rest Timer'),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('01:30'), findsOneWidget);
      },
    );

    testWidgets(
      'supports Dynamic Island notification morph in WorkoutPrefsHeader',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        container.read(notificationIslandProvider.notifier).show(
              FtNotificationItem(
                id: 'workout-pref-island',
                type: FtNotificationType.workoutComplete,
                title: 'Rest timer ready',
                body: 'Default rest set to 01:30',
                timestamp: DateTime(2026, 12, 1, 8, 30),
              ),
            );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.textContaining('Rest timer ready'), findsOneWidget);

        // Dismiss island cleanly before dispose so timers do not remain active.
        container.read(notificationIslandProvider.notifier).collapse();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'adapts live to Light, Slate Dark, OLED Black, custom accent, and glass settings',
      (tester) async {
        const customAccent = Color(0xFF0EA5E9);
        const initialSettings = ThemeSettings(
          themeMode: ThemeMode.dark,
          useOledBlack: true,
          accentColorValue: 0xFF0EA5E9,
          enableGlassTransparency: true,
          blurIntensity: 4.0,
        );
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(themeNotifierProvider.notifier)
            .setThemeMode(ThemeMode.dark);
        await container
            .read(themeNotifierProvider.notifier)
            .toggleOledBlack(true);
        await container
            .read(themeNotifierProvider.notifier)
            .setAccentColor(customAccent);
        await container
            .read(themeNotifierProvider.notifier)
            .setBlurIntensity(4.0);

        await tester.pumpWidget(
          buildTestApp(
            container: container,
            themeSettings: initialSettings,
          ),
        );
        await tester.pumpAndSettle();

        // Rest timer preview picks up custom accent primary color
        final restPreview = tester.widget<Text>(find.text('01:30'));
        expect(restPreview.style?.color, customAccent);

        // Glass card responds to blurIntensity and enableGlassTransparency
        final firstCardContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(FtSettingsCard).first,
                matching: find.byType(Container),
              )
              .first,
        );
        final subtleColor =
            (firstCardContainer.decoration as BoxDecoration).color!;
        expect(subtleColor.a, lessThan(1.0));

        await container
            .read(themeNotifierProvider.notifier)
            .toggleGlassTransparency(false);
        await tester.pumpAndSettle();

        final solidCardContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(FtSettingsCard).first,
                matching: find.byType(Container),
              )
              .first,
        );
        final solidColor =
            (solidCardContainer.decoration as BoxDecoration).color!;
        expect(solidColor.a, equals(1.0));
      },
    );

    testWidgets(
      'survives large text scale (1.4x) without layout overflow',
      (tester) async {
        await tester.pumpWidget(buildTestApp(textScale: 1.4));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Workout Preferences'), findsOneWidget);
      },
    );
  });
}
