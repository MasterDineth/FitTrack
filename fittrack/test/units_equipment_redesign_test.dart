import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fittrack/presentation/providers/notifications_provider.dart';
import 'package:fittrack/presentation/providers/shared_preferences_provider.dart';
import 'package:fittrack/presentation/providers/theme_provider.dart';
import 'package:fittrack/presentation/providers/workout_settings_provider.dart';
import 'package:fittrack/presentation/screens/dashboard/widgets/ft_pressable.dart';
import 'package:fittrack/presentation/screens/settings/notifications/widgets/notification_segmented_control.dart';
import 'package:fittrack/presentation/screens/settings/units_equipment/widgets/gym_profile_section.dart';
import 'package:fittrack/presentation/screens/settings/units_equipment/widgets/hardware_defaults_card.dart';
import 'package:fittrack/presentation/screens/settings/units_equipment/widgets/measurements_section.dart';
import 'package:fittrack/presentation/screens/settings/units_equipment/widgets/units_header.dart';
import 'package:fittrack/presentation/screens/settings/units_equipment_screen.dart';
import 'package:fittrack/presentation/screens/settings/widgets/ft_settings_card.dart';
import 'package:fittrack/presentation/screens/settings/widgets/settings_group_card.dart';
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
      home: const UnitsEquipmentScreen(),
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

  group('UnitsEquipmentScreen Redesign', () {
    testWidgets(
      'renders root canvas, constrained layout, Category A header, and 48dp back hit target',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
        expect(scaffold.backgroundColor, Colors.transparent);
        expect(scaffold.appBar, isNull);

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
        expect(find.byType(UnitsHeader), findsOneWidget);
        expect(find.byType(FtDynamicHeader), findsOneWidget);
        expect(find.byType(FtNotificationBell), findsOneWidget);
        expect(find.byType(FtHeaderAvatar), findsNothing);
        expect(find.text('Units & Equipment'), findsOneWidget);
        expect(find.text('Measurements & default gym hardware'), findsOneWidget);

        // Back button: 40x40 GlassSurface inside >=48x48 FtPressable
        final backPressable = find
            .descendant(
              of: find.byType(UnitsHeader),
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
      'renders all 3 sections with segmented controls, hardware chips, and 4 gym profile rows',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        expect(find.byType(MeasurementsSection), findsOneWidget);
        expect(find.byType(HardwareDefaultsCard), findsOneWidget);
        expect(find.byType(GymProfileSection), findsOneWidget);
        expect(find.byType(SettingsGroupCard), findsOneWidget);
        expect(find.byType(NotificationSegmentedControl<String>), findsNWidgets(3));

        expect(find.text('MEASUREMENTS'), findsOneWidget);
        expect(find.text('Weight Unit'), findsOneWidget);
        expect(find.text('Distance Unit'), findsOneWidget);
        expect(find.text('Body Measurements'), findsOneWidget);

        expect(find.text('HARDWARE DEFAULTS'), findsOneWidget);
        expect(find.text('Standard Barbell Weight'), findsOneWidget);
        expect(find.text('20.0 kg'), findsOneWidget);
        expect(find.text('15.0 kg'), findsOneWidget);
        expect(find.text('25.0 kg'), findsOneWidget);
        expect(find.text('10.0 kg'), findsNWidgets(2)); // 10kg barbell + 10kg ez-bar
        expect(find.text('EZ-Curl Bar Weight'), findsOneWidget);
        expect(find.text('7.5 kg'), findsOneWidget);
        expect(find.text('12.5 kg'), findsOneWidget);
        expect(find.text('5.0 kg'), findsOneWidget);

        // Verify all 4 Standard Barbell chips sit on a single horizontal row
        final barbellLabels = ['20.0 kg', '15.0 kg', '25.0 kg', '10.0 kg'];
        final barbellRects = [
          for (int i = 0; i < barbellLabels.length; i++)
            tester.getRect(
              find
                  .ancestor(
                    of: i == 3
                        ? find.text(barbellLabels[i]).first
                        : find.text(barbellLabels[i]),
                    matching: find.byType(GlassSurface),
                  )
                  .first,
            ),
        ];
        for (int i = 0; i < barbellRects.length; i++) {
          expect(
            (barbellRects[i].center.dy - barbellRects[0].center.dy).abs(),
            lessThan(1.0),
          );
          if (i > 0) {
            expect(
              barbellRects[i].left,
              greaterThanOrEqualTo(barbellRects[i - 1].right),
            );
          }
        }

        expect(find.text('GYM EQUIPMENT PROFILE'), findsOneWidget);
        expect(find.text('Full Commercial Gym'), findsOneWidget);
        expect(find.text('Home Gym / Power Rack'), findsOneWidget);
        expect(find.text('Dumbbells & Benches Only'), findsOneWidget);
        expect(find.text('Bodyweight Only'), findsOneWidget);
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'tapping unit toggles updates provider, persists, and converts hardware chips to lbs',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        // Switch Weight Unit to lbs
        await tester.tap(find.text('lbs'));
        await tester.pumpAndSettle();

        expect(container.read(workoutSettingsNotifierProvider).weightUnit, 'lbs');
        expect(prefs.getString('workout_settings_weightUnit'), 'lbs');

        // Hardware chips convert display to imperial lbs while retaining canonical kg
        expect(find.text('45.0 lbs'), findsOneWidget);
        expect(find.text('35.0 lbs'), findsOneWidget);
        expect(find.text('55.0 lbs'), findsOneWidget);
        expect(find.text('22.0 lbs'), findsOneWidget);
        expect(find.text('25.0 lbs'), findsOneWidget);
        expect(find.text('15.0 lbs'), findsOneWidget);
        expect(find.text('30.0 lbs'), findsOneWidget);
        expect(find.text('10.0 lbs'), findsOneWidget);

        // Tap 35.0 lbs barbell chip -> stores 15.0 kg canonically
        await tester.tap(find.text('35.0 lbs'));
        await tester.pumpAndSettle();
        expect(container.read(workoutSettingsNotifierProvider).barbellWeight, 15.0);
        expect(prefs.getDouble('workout_settings_barbellWeight'), 15.0);

        // Tap 15.0 lbs EZ-bar chip -> stores 7.5 kg canonically
        await tester.tap(find.text('15.0 lbs'));
        await tester.pumpAndSettle();
        expect(container.read(workoutSettingsNotifierProvider).ezBarWeight, 7.5);
        expect(prefs.getDouble('workout_settings_ezBarWeight'), 7.5);

        // Switch Distance & Body units
        await tester.tap(find.text('mi'));
        await tester.pumpAndSettle();
        expect(container.read(workoutSettingsNotifierProvider).distanceUnit, 'mi');
        expect(prefs.getString('workout_settings_distanceUnit'), 'mi');

        await tester.tap(find.text('in'));
        await tester.pumpAndSettle();
        expect(container.read(workoutSettingsNotifierProvider).bodyUnit, 'in');
        expect(prefs.getString('workout_settings_bodyUnit'), 'in');
      },
    );

    testWidgets(
      'selecting gym profile row updates provider and moves checkmark',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        expect(
          container.read(workoutSettingsNotifierProvider).gymProfile,
          'Home Gym / Power Rack',
        );

        await tester.tap(find.text('Full Commercial Gym'));
        await tester.pumpAndSettle();

        expect(
          container.read(workoutSettingsNotifierProvider).gymProfile,
          'Full Commercial Gym',
        );
        expect(prefs.getString('workout_settings_gymProfile'), 'Full Commercial Gym');
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);

        await tester.tap(find.text('Bodyweight Only'));
        await tester.pumpAndSettle();

        expect(
          container.read(workoutSettingsNotifierProvider).gymProfile,
          'Bodyweight Only',
        );
        expect(prefs.getString('workout_settings_gymProfile'), 'Bodyweight Only');
      },
    );

    testWidgets(
      'supports Dynamic Island notification morph in UnitsHeader',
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
                id: 'units-island-test',
                type: FtNotificationType.workoutComplete,
                title: 'Units updated',
                body: 'Barbell weight saved',
                timestamp: DateTime(2026, 12, 1, 9, 0),
              ),
            );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.textContaining('Units updated'), findsOneWidget);

        container.read(notificationIslandProvider.notifier).collapse();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'adapts live to OLED Black, custom accent, and glass transparency settings',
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

        await container.read(themeNotifierProvider.notifier).setThemeMode(ThemeMode.dark);
        await container.read(themeNotifierProvider.notifier).toggleOledBlack(true);
        await container.read(themeNotifierProvider.notifier).setAccentColor(customAccent);
        await container.read(themeNotifierProvider.notifier).setBlurIntensity(4.0);

        await tester.pumpWidget(
          buildTestApp(
            container: container,
            themeSettings: initialSettings,
          ),
        );
        await tester.pumpAndSettle();

        // Selected hardware chip GlassSurface uses customAccent borderTint
        final selectedChipGlass = tester.widgetList<GlassSurface>(
          find.descendant(
            of: find.byType(HardwareDefaultsCard),
            matching: find.byType(GlassSurface),
          ),
        ).where((g) => g.borderTint == customAccent);
        expect(selectedChipGlass.length, 2); // 20.0 kg barbell + 10.0 kg ez-bar

        // Glass card responds to enableGlassTransparency toggle
        final firstCardContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(FtSettingsCard).first,
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          (firstCardContainer.decoration as BoxDecoration).color!.a,
          lessThan(1.0),
        );

        await container.read(themeNotifierProvider.notifier).toggleGlassTransparency(false);
        await tester.pumpAndSettle();

        final solidCardContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(FtSettingsCard).first,
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          (solidCardContainer.decoration as BoxDecoration).color!.a,
          equals(1.0),
        );
      },
    );

    testWidgets(
      'survives large text scale (1.4x) without layout overflow',
      (tester) async {
        await tester.pumpWidget(buildTestApp(textScale: 1.4));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Units & Equipment'), findsOneWidget);
      },
    );
  });
}
